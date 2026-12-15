// Luanti
// SPDX-License-Identifier: LGPL-2.1-or-later

#include "mapgen_volcanic.h"
#include <cmath>
#include "emerge.h"
#include "mapnode.h"
#include "voxel.h"
#include "voxelalgorithms.h"

namespace {
constexpr s32 VOLCANO_SPACING = 384;
constexpr float VOLCANO_RADIUS = 112.0f;
constexpr float CRATER_RADIUS = 24.0f;
s32 floorDivVolcanic(s32 value, s32 divisor) {
	s32 quotient = value / divisor;
	if (value % divisor < 0) --quotient;
	return quotient;
}
const NoiseParams np_volcanic_mountains(
	0.0, 1.0, v3f(210.0, 150.0, 210.0), 3813, 4, 0.55, 2.0);
}

MapgenVolcanicParams::MapgenVolcanicParams() {
	mgtype = MAPGEN_VOLCANIC;
	np_trees = NoiseParams(-0.72, 0.28, v3f(250.0, 250.0, 250.0), 2, 4, 0.66, 2.0);
}

MapgenVolcanic::MapgenVolcanic(MapgenVolcanicParams *params, EmergeParams *emerge)
	: MapgenV6(params, emerge) {
	id = MAPGEN_VOLCANIC;
	spflags |= MGV6_TREES;
}

MapgenVolcanic::VolcanoInfo MapgenVolcanic::getVolcanoInfo(v2s16 p) const {
	const s32 cell_x = floorDivVolcanic(p.X, VOLCANO_SPACING);
	const s32 cell_z = floorDivVolcanic(p.Y, VOLCANO_SPACING);
	VolcanoInfo best{100000.0f, 0.0f, false};
	for (s32 dz = -1; dz <= 1; ++dz) for (s32 dx = -1; dx <= 1; ++dx) {
		const s32 gx = cell_x + dx, gz = cell_z + dz;
		const u32 hash = getBlockSeed2(v3s16(gx, 0, gz), seed);
		const s32 jitter_x = (s32)(hash % 181) - 90;
		const s32 jitter_z = (s32)((hash >> 8) % 181) - 90;
		const float cx = (float)(gx * VOLCANO_SPACING + jitter_x);
		const float cz = (float)(gz * VOLCANO_SPACING + jitter_z);
		const float rx = p.X - cx, rz = p.Y - cz;
		const float distance = std::sqrt(rx * rx + rz * rz);
		if (distance < best.distance) {
			best.distance = distance;
			const float slope = rangelim(1.0f - distance / VOLCANO_RADIUS, 0.0f, 1.0f);
			best.cone_height = 92.0f * slope * slope;
			best.crater = distance < CRATER_RADIUS;
		}
	}
	return best;
}

float MapgenVolcanic::getVolcanicTerrainLevel(v2s16 p) const {
	const float broad = NoiseFractal2D(&np_volcanic_mountains, p.X, p.Y, seed);
	const float ridges = 1.0f - std::fabs(NoiseFractal2D(
		&np_volcanic_mountains, p.X + 731, p.Y - 419, seed + 17));
	const VolcanoInfo volcano = getVolcanoInfo(p);
	float level = 12.0f + broad * 18.0f + ridges * 28.0f + volcano.cone_height;
	if (volcano.crater)
		level -= 34.0f * (1.0f - volcano.distance / CRATER_RADIUS);
	return rangelim(level, -20.0f, 260.0f);
}

float MapgenVolcanic::baseTerrainLevelFromNoise(v2s16 p) {
	return getVolcanicTerrainLevel(p);
}

float MapgenVolcanic::baseTerrainLevelFromMap(int index) {
	const s16 x = node_min.X + index % ystride;
	const s16 z = node_min.Z + index / ystride;
	return getVolcanicTerrainLevel(v2s16(x, z));
}

int MapgenVolcanic::getSpawnLevelAtPoint(v2s16 p) {
	return (int)getVolcanicTerrainLevel(p) + MGV6_AVERAGE_MUD_AMOUNT + 2;
}

void MapgenVolcanic::makeChunk(BlockMakeData *data) {
	MapgenV6::makeChunk(data);
	addVolcanicLava(data);
}

void MapgenVolcanic::addVolcanicLava(BlockMakeData *data) {
	assert(data && data->vmanip);
	if (c_lava_source == CONTENT_IGNORE) return;
	MapNode lava(c_lava_source);
	const v3s32 &extent = vm->m_area.getExtent();
	for (s16 z = node_min.Z; z <= node_max.Z; ++z) {
		for (s16 x = node_min.X; x <= node_max.X; ++x) {
			const v2s16 p(x, z);
			const VolcanoInfo volcano = getVolcanoInfo(p);
			s16 ground = find_stone_level(p);
			if (ground < vm->m_area.MinEdge.Y || ground >= node_max.Y) continue;
			// V6 adds a thin dirt/gravel/sand surface above the stone.
			// Put lava above that layer, not buried inside it.
			for (s16 y = ground + 1; y <= node_max.Y; ++y) {
				const content_t c = vm->m_data[vm->m_area.index(x, y, z)].getContent();
				if (c == c_dirt || c == c_dirt_with_grass || c == c_gravel ||
						c == c_sand || c == c_desert_sand)
					ground = y;
				else
					break;
			}
			if (ground >= node_max.Y) continue;
			const bool crater_lake = volcano.crater && volcano.distance < CRATER_RADIUS - 3.0f;
			const float spawn_distance = std::sqrt((float)x * x + (float)z * z);
			const bool spawn_lava_ring = spawn_distance >= 9.0f && spawn_distance <= 17.0f;
			if (!crater_lake && !spawn_lava_ring) continue;
			u32 vi = vm->m_area.index(x, ground + 1, z);
			if (!vm->m_area.contains(vi) || vm->m_data[vi].getContent() == CONTENT_IGNORE) continue;
			if (!ndef->get(vm->m_data[vi]).buildable_to &&
					vm->m_data[vi].getContent() != CONTENT_AIR) continue;
			vm->m_data[vi] = lava;
			if (crater_lake && volcano.distance < CRATER_RADIUS * 0.55f) {
				u32 below = vi;
				VoxelArea::add_y(extent, below, -1);
				if (vm->m_area.contains(below) && vm->m_data[below].getContent() == CONTENT_AIR)
					vm->m_data[below] = lava;
			}
		}
	}
	updateLiquid(&data->transforming_liquid, full_node_min, full_node_max);
	if (flags & MG_LIGHT)
		calcLighting(node_min - v3s16(1, 1, 1) * MAP_BLOCKSIZE,
			node_max + v3s16(1, 0, 1) * MAP_BLOCKSIZE, full_node_min, full_node_max);
}
