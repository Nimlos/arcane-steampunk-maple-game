# Keelward funnel steam

[Visual target](../../targets/keelward-v1.png) · [Pixelaite source](steam.lua) · [Native strip](steam.png)

Draw one copy behind each copper lip of the [passenger steamer](../keelward-steamer/).
Use normal alpha blending at native size and the ship’s 100% scroll.
The upper-left light catches each billow as the wind carries it up and right.

`Steam` loops over 48 horizontal 80 × 56 frames at 100 ms per frame.
The jet spans x3–13 at the foot. Keep its centre (8, 55) on the rim
and stagger the three copies by 16 frames.

| Funnel | World origin | World rim centre | Offset |
| --- | --- | --- | --- |
| Bow | (1619, 1) | (1627, 56) | 0 ms |
| Middle | (1656, 4) | (1664, 59) | 1600 ms |
| Stern | (1687, 5) | (1695, 60) | 3200 ms |
