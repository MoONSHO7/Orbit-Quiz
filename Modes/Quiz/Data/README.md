# Quiz persistence

## Description
Quiz state and personal scoring records.

## Purpose
Keep Quiz receipts and accounting within the mode's saved-data boundary.

## Implementation
`Data.xml` loads `PersonalScores.lua` and `Store.lua` before the application store binds mode state.
