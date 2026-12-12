# Glitch UI themes

This directory contains the first theme assets for the Glitch-owned UI/HUD implementation.

The theme format and initial palette definitions are adapted from TeamAcedia/EclipseClient
(commit e7f2bee90d34aa33d10ede36b08efa87bb43814c). Original project notices and licensing
remain applicable; see the repository's LICENSE.txt and COPYING.LESSER.

These files are palette data only. They are not yet wired into Glitch's menu or HUD renderer.
The renderer and menu integration will be ported separately against Glitch's current Luanti
5.19-dev-compatible source, without replacing the engine or importing Eclipse account/network
features.
