# Willow shower

[The Supper Bend painting](../../../production/supper-bend/concept-01.png)
sets the wind direction and the cool light around the shelter. The veil
stays still as fine rain blows down to the left and beads split on row 255.

Place 16 tiles in front of the river and willows, behind the shelter and
route. For tile `i` from 0 to 15 use `(160 * i, 0)`, native scale, full
opacity and `Loop` at speed 100. Set `offsetMs` to `(500 * i) % 1200`.
Each 160 × 256 tile includes the streaks arriving from its right neighbour
five frames ahead. The strip has 12 frames of 100 ms each.
