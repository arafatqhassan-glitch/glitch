// Luanti
// SPDX-License-Identifier: LGPL-2.1-or-later

#include "mapgen_glitch.h"

#include <memory>
#include "emerge.h"

namespace
{
	// Each 8x8 mapgen-chunk region uses one terrain family. This keeps
	// neighbouring chunks consistent while allowing broad, varied regions.
	constexpr s32 REGION_CHUNKS = 8;

	s32 floorDiv(s32 value, s32 divisor)
	{
		s32 quotient = value / divisor;
		s32 remainder = value % divisor;
		if (remainder < 0)
			--quotient;
		return quotient;
	}
}

MapgenGlitch::MapgenGlitch(MapgenParams *params, EmergeParams *emerge)
	: Mapgen(MAPGEN_GLITCH, params, emerge)
{
}

MapgenType MapgenGlitch::getRegionMapgen(s32 x, s32 z) const
{
	const s32 region_x = floorDiv(x, csize.X * REGION_CHUNKS);
	const s32 region_z = floorDiv(z, csize.Z * REGION_CHUNKS);
	const u32 roll = getBlockSeed2(v3s16(region_x, 0, region_z), seed) % 100;

	// Weighted mix: V7 20%, Valleys 20%, Carpathian 15%, V6 15%,
	// V5 10%, Flat 10%, Fractal 10%. Singlenode is intentionally excluded:
	// it is an empty-world utility rather than a terrain style.
	if (roll < 20)
		return MAPGEN_V7;
	if (roll < 40)
		return MAPGEN_VALLEYS;
	if (roll < 55)
		return MAPGEN_CARPATHIAN;
	if (roll < 70)
		return MAPGEN_V6;
	if (roll < 80)
		return MAPGEN_V5;
	if (roll < 90)
		return MAPGEN_FLAT;
	return MAPGEN_FRACTAL;
}

Mapgen *MapgenGlitch::createRegionMapgen(MapgenType type) const
{
	std::unique_ptr<MapgenParams> params(Mapgen::createMapgenParams(type));
	if (!params)
		return nullptr;

	params->mgtype = type;
	params->seed = (u64)(u32)seed;
	params->water_level = water_level;
	params->mapgen_limit = mapgen_limit;
	params->chunksize = v3s16(
		csize.X / MAP_BLOCKSIZE,
		csize.Y / MAP_BLOCKSIZE,
		csize.Z / MAP_BLOCKSIZE);
	params->flags = flags;

	// The delegated mapgen temporarily shares this EmergeParams instance.
	// Its pointer is cleared before destruction so this wrapper remains
	// the sole owner.
	Mapgen *child = Mapgen::createMapgen(type, params.get(), m_emerge);
	return child;
}

void MapgenGlitch::makeChunk(BlockMakeData *data)
{
	assert(data);
	const v3s16 node_min = data->blockpos_min * MAP_BLOCKSIZE;
	MapgenType type = getRegionMapgen(node_min.X, node_min.Z);
	Mapgen *child = createRegionMapgen(type);
	if (!child)
		return;

	child->makeChunk(data);
	child->m_emerge = nullptr;
	delete child;
}

int MapgenGlitch::getSpawnLevelAtPoint(v2s16 p)
{
	MapgenType type = getRegionMapgen(p.X, p.Y);
	Mapgen *child = createRegionMapgen(type);
	if (!child)
		return 0;

	int level = child->getSpawnLevelAtPoint(p);
	child->m_emerge = nullptr;
	delete child;
	return level;
}
