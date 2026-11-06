# Games Core

## Description
The shared game-type descriptor registry.

## Purpose
Let the application resolve a mode without depending on Quiz.

## Implementation
`Core.xml` loads `GameTypes.lua` after application startup. Mode registration publishes descriptors consumed by the
app and setup UI. Each mode owns its own rules and state.
