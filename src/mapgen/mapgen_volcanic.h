// Luanti
// SPDX-License-Identifier: LGPL-2.1-or-later

#pragma once
#include "mapgen_v6.h"

struct MapgenVolcanicParams : public MapgenV6Params {
	MapgenVolcanicParams();
};

class MapgenVolcanic : public MapgenV6 {
public:
	MapgenVolcanic(MapgenVolcanicParams *params, EmergeParams *emerge);
	MapgenType getType() const override { return MAPGEN_VOLCANIC; }
	float baseTerrainLevelFromNoise(v2s16 p) override;
	float baseTerrainLevelFromMap(int index) override;
	int getSpawnLevelAtPoint(v2s16 p) override;
	void makeChunk(BlockMakeData *data);
private:
	struct VolcanoInfo { float distance; float cone_height; bool crater; };
	VolcanoInfo getVolcanoInfo(v2s16 p) const;
	float getVolcanicTerrainLevel(v2s16 p) const;
	void addVolcanicLava(BlockMakeData *data);
};
