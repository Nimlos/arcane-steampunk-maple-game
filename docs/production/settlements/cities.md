# Eight cities · What it feels like to arrive

**Second review · 1 January 2027 · Eight visual references approved.** Open
**Eight cities** on the [private desk](../art-previews.md) and choose
**Open interactive preview**. The gallery preserves the comparison as shown.
The [approved pictures](../../art/targets/README.md#eight-cities) are the
eight selections from this version, including three original paintings.

The [city briefs](city-feel.md) came before the second round of commissions.
We kept three paintings, sent five back and compared the results at game
size. See the [creative review](city-review.md) for what we asked each
artist to keep, the intermediate pictures and the reasons for these choices.

| City and brief | What to look for | Approved revision | Original in the first gallery |
| --- | --- | --- | --- |
| [Caelbridge](../commission-hall/brief.md) | The invitation to join an expedition | `city-commission-hall.4` | `city-commission-hall.2` |
| [Keelward](../keelward/brief.md) | How easily people trust the guard | `city-keelward.1` | `city-keelward.1` |
| [Veyra](../veyra/brief.md) | A delivery that never breaks stride | `city-veyra.3` | `city-veyra.1` |
| [Vesper Cape](../vesper-cape/brief.md) | The trick behind the sudden gust | `city-vesper-cape.1` | `city-vesper-cape.1` |
| [Ochrewell](../ochrewell/brief.md) | A whole neighbourhood celebrating one repair | `city-ochrewell.3` | `city-ochrewell.1` |
| [Lumaire](../lumaire/brief.md) | The instant a child recognises a sail | `city-lumaire.1` | `city-lumaire.1` |
| [Sovelle](../sovelle/brief.md) | Someone saving you the first slice | `city-sovelle.2` | `city-sovelle.1` |
| [Merecross](../merecross/brief.md) | A friend in a familiar place on a changing shore | `city-merecross.3` | `city-merecross.1` |

## Take a look

1. Select **Hide notes** before opening a picture. Imagine standing there.
   What has just happened? Where would you wait for a friend? Use the
   arrows to change cities and **Esc** to return to the overview.
2. Select **Show notes** for the feeling, the artist’s brief and the
   recommendation. **Around the corner** takes the same feeling into
   another street. **Sound direction** describes the proposed music,
   ambience and effects. The gallery is silent.
3. On the five revised cities, **Compare original** puts the new study
   first and the earlier painting beside it or below it on a phone.
   **640 × 360** shows game size where the screen allows.
   **Compare Plaza** brings up the approved
   [Founders’ Plaza](../../art/targets/README.md#founders-plaza).
4. **Save PNG** downloads the full painting. **Print all eight** lays out
   the recommendations on eight landscape A4 pages. Save as PDF for a
   copy with the Traveller’s impressions and local customs.

The [settlement map](brief.md) records the first job in Caelbridge at
10, the family homes at 30 and 70 and the frontier at 120. Keep the two
smaller job towns, Duskmere and Kitesend, for separate town studies.
Approval covers the pictured environments. The separate
[Keelward playtest](../keelward/brief.md#first-playable-street) established
a five-screen street with a short return walk as a reference for major
cities. On 2 January 2027 the owner approved
[Veyra’s lift market](../veyra/brief.md#first-playable-street) for the
connected game. Its five screens include eight gates, two upper walks
and a tea lift that runs alongside the freight service.

## Private records

| Gallery | Date | Standalone HTML SHA-256 |
| --- | --- | --- |
| `eight-cities.2` | 1 January 2027 | `b365a290e4fdde6651281bb5300a0bb016469ebd163f61ebaa8403529d7a0019` |
| `eight-cities.1` | 31 December 2026 | `adadf7f913edbe75953d8c2f0b544ba46bd3033d40d17adf1927323ee9145d73` |

The [painting records](cities.json) pin all 13 gallery PNGs by SHA-256.
Keep [the first prompts](city-prompts.md) and [the new commissions](city-prompts-02.md)
with the relevant built-in ImageGen studies. The areas and everyday customs
are proposals. The approved skyline, plaza and settlement spacing retain their
[existing scope](../../studio-direction.md#the-adventure).

## Reproduce the private review

From this directory use the project Python environment with Chromium.
The generator reads the feeling, first impression and visible test in
each section of [city-feel.md](city-feel.md). It takes **Around the corner**
and **Audio** from the corresponding area brief. It verifies the images
in the local `private/` directory or retrieves the matching copies from
the studio desktop’s local review desk. Keep unapproved PNGs and exports
out of Git. The exported review works offline.

```sh
python3 cities.py > /tmp/eight-cities-v2.html
python3 check_cities.py /tmp/eight-cities-v2.html
```
