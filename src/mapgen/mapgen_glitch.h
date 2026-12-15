// Luanti
// SPDX-License-Identifier: LGPL-2.1-or-later

#pragma once

#include "mapgen.h"

class MapgenGlitch : public Mapgen {
public:
	MapgenGlitch(MapgenParams *params, EmergeParams *emerge);
	~MapgenGlitch() override = default;

	MapgenType getType() const override { return MAPGEN_GLITCH; }
	void makeChunk(BlockMakeData *data) override;
	int getSpawnLevelAtPoint(v2s16 p) override;

private:
	MapgenType getRegionMapgen(s32 x, s32 z) const;
	Mapgen *createRegionMapgen(MapgenType type) const;
};
