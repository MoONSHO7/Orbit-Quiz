# Quiz presentation

## Description
Quiz HUD, scores, host controls, preferences and streak feedback.

## Purpose
Give the Quiz controller a presentation boundary for its session state.

## Implementation
`SoundMedia.lua` declares assets during app setup. `UI.xml` loads Quiz views after shared controls, before app setup
and mode registration.
