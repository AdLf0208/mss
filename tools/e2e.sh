#!/usr/bin/env bash
# Fail-capable in-game leg for the MSS first slice: three carried structure
# families placed through `/place structure`, counted from the requested
# anchor (player teleported to the anchor, `ctl find-block <sig> 48` before
# and after). Seed 20261105; every signature is 0 in its box before the place
# (asserted), so the after-count can only be the placed template's.
#
# Method notes (measured in probes, see evidence/mss/probe*.log):
# - a `fill` clear of the whole box is refused by the pin
#   ("Too many blocks ... maximum 32768"), so sites are proven empty by the
#   before-counts instead of cleared;
# - requested y=100 reproduces the sampled-anchor placement for the small
#   families (the reply repeats the requested position); counts are taken at
#   that anchor after a settle wait.
# - Slice mss-legs2: `/place` samples start_height from the level RNG, so
#   the same site lands at a different height/rotation per run and an
#   anchor-radius `find-block` can clip a rotated template to zero (the
#   first legs2 run: mushroom mycelium 323 but red_mushroom_block 0 in
#   radius 48). Legs A-C therefore count with `ctl blocks` 32x32x32 boxes
#   (the 32768-block request cap) over a 64x64 footprint, y[32,319] —
#   the same method leg E uses. Thresholds and before==0 site proofs are
#   unchanged from slice 1.
#
# Legs (all in the modded run):
#  A. `mss:tree_1` (uniform absolute start_height 35..100, size 2):
#     `minecraft:moss_block` 0 -> >= 10. Threshold derived from the start
#     template `1_21_0/tree_1`: 44 moss_block blocks in its palette (3718
#     blocks total, 13x22x13); the observed count is exactly 44.
#  B. `mss:mushroom` (size 1): `minecraft:mycelium` 0 -> >= 100 and
#     `minecraft:red_mushroom_block` 0 -> >= 50. Start template
#     `1_21_4/mushroom` (35x27x30) carries 323 mycelium and 175
#     red_mushroom_block; observed 323 and 144 (the 48-radius box clips the
#     template's far corner).
#  C. `mss:desert_well` (size 1): `minecraft:mangrove_roots` 0 -> >= 50.
#     Start template `1_21_5/desert_well` (26x44x26) carries 204
#     mangrove_roots; observed 111 inside the 48-radius box.
#  D. `mss:not_a_structure` is refused by name.
#  E. `mss:desert_pyramid` (size 2, start template `1_21_9/desert_pyramid`
#     48x48x48) + its own chest. Thresholds derived from the carried
#     templates before playing (slice mss-legs2, probes in
#     evidence/mss/legs2-probe*.log): the start template carries exactly
#     6491 `minecraft:sandstone` blocks (same count in the 1_21_5 and
#     1_21_0 files); the assertion requires >= 4000 of them in the placed
#     volume, 0 before. `/place` samples the structure's start_height
#     (uniform absolute 45..150) and projects to the surface, so the
#     pyramid lands high (observed y160..287 depending on the chunk seed)
#     and `ctl find-block` from below the anchor misses it entirely
#     (probe4) — the leg counts with `ctl blocks` 32x32x32 boxes (the
#     32768-block request cap) over the volume x[-32,31] z[1264,1327]
#     y[96,319] instead. The start template's two chests carry
#     `LootTable: mss:rare` (rolls uniform 3..7, bonus 0, 27 weighted item
#     entries, no empty entry); the top piece's double chest carries
#     `mss:general`. The leg interacts with the first single chest the
#     scan finds, parses `ctl container`, and asserts >= 3 stacks with
#     every item id in the carried union (mss:rare's 27 ids plus
#     mss:general's iron_nugget/gold_nugget/bread/apple/coal/torch/
#     string/arrow, plus minecraft:enchanted_book: both tables' `book`
#     entries carry enchant_with_levels, which yields the enchanted
#     form). Standing next to a chest at y~190 needs the command
#     `tp @s` plus a solid floor under the stand cell (probe6/7/8: a
#     plain `ctl tp` there falls/respawns; sand/water below also falls).
#
#  F. `mss:volcano` (size 5, start template `1_21_0/volcano` 48x41x48)
#     at the fresh site 0/2000: `minecraft:black_concrete` 0 -> >= 2000 in
#     the +-96 footprint volume y[32,319]. Derived before playing (slice
#     mss-legs3, probe `legs3-probe.log`): the start template carries
#     exactly 2422 black_concrete; its side pieces carry 16+168+215 more
#     (2821 assembled, the probe's wide128 total). The threshold sits
#     below the start template alone, so it holds whichever pieces the
#     sampled rotation attaches inside the volume. black_concrete does
#     not generate naturally, and the before-count proves the site empty.
#  G. `mss:small_oak_house` (size 1, start template `1_21_4/small_oak_house`
#     29x48x35) at the fresh site 0/2400: `minecraft:cobblestone_stairs`
#     0 -> >= 50 (template carries exactly 92; the probe measured all 92
#     inside the central 64-box at y128..191). Counted with the same
#     32^3-box volume as legs A-C; the sampled start_height puts the
#     house high (slice 1 probe3 saw cobblestone only at y192..319), so
#     the box spans y[32,319] and the before-count proves the site empty.
#  E2 (inside leg E's placed pyramid): the top piece's `mss:general`
#     double chest (type=left/right pair the leg-E scan finds) is
#     interacted the same way and its parsed `ctl container` asserted
#     wholly inside the carried mss:general union: iron_ingot,
#     iron_nugget, emerald, gold_nugget, bread, apple, coal, torch,
#     string, arrow, gold_ingot, book, enchanted_book (the
#     enchant_with_levels form of general's `book` entry), golden_apple,
#     diamond. Rolls: pool1 uniform 1..3 + pool2 uniform 2..4 (+ pool3
#     0..1 weighted), so >= 3 stacks per half are guaranteed; the probe
#     measured 11 stacks (both halves rolled) with ids
#     {apple, coal, iron_nugget}.
#  F2 (inside leg F's placed volcano): single chests are scanned in the
#     volcano volume and interacted in (y,x,z) order until one rolls a
#     crystal-only id (amethyst_shard, amethyst_block, tinted_glass,
#     experience_bottle, spyglass, lapis_lazuli or echo_shard -- none of
#     which mss:rare, the volcano's other chest table, can produce); that
#     chest is a carried `mss:crystal` chest (start template carries four
#     at relative [17,21,34] [18,21,35] [22,22,42] [44,25,29], side pieces
#     two more). Its parsed `ctl container` is asserted >= 4 stacks
#     (crystal pools roll 3..5 + 1..2) wholly in the carried crystal union:
#     iron_ingot, gold_ingot, emerald, diamond, amethyst_shard,
#     amethyst_block, tinted_glass, experience_bottle, spyglass,
#     iron_nugget, gold_nugget, lapis_lazuli, echo_shard. The legs4 probe
#     identified crystal chests at -30/180/1987 (amethyst_shard),
#     6/180/1989 (tinted_glass), 1/181/1981 (lapis_lazuli) and
#     -32/182/1952 (amethyst_block+tinted_glass) at this deterministic site.
#  G2 (inside leg G's placed small_oak_house): the template's two single
#     chests are scanned in the central 64-box (the `mss:empty` chest and
#     the `mss:houses_uncommon` chest at relative [14,37,13]); each is
#     interacted the same way. The houses_uncommon chest is asserted
#     >= 2 stacks (pool1 rolls 2..5, pool2 0..1) wholly in the carried
#     houses_uncommon union: charcoal, coal, iron_ingot, gold_nugget,
#     bread, cooked_chicken, flint_and_steel, emerald, clock, compass,
#     leather_chestplate, golden_apple, book, enchanted_book (the
#     enchant_with_levels form of its book entry), potion, iron_sword,
#     ender_pearl, diamond. The other chest's roll is asserted wholly in
#     the carried mss:empty union {cobweb, string} (or empty).
#  H. `mss:tree_2` (size 2, start template `1_21_0/tree_2` 17x25x17, the
#     only piece: no jigsaw blocks) at the fresh site 0/3200:
#     `minecraft:oak_wood` 0 -> >= 20 (template carries exactly 40; the
#     legs4 probe measured all 40, and podzol 23, in the central 64-box).
#  I. `mss:small_deepslate_house` (size 1, start template
#     `1_21_4/small_deepslate_house` 32x37x34) at the fresh site 0/3600:
#     `minecraft:deepslate_tiles` 0 -> >= 35 (template carries exactly 71;
#     the legs4 probe measured all 71 in the central 64-box).
#  I2 (inside leg I's placed house): the template's `mss:houses_uncommon`
#     double chest at relative [11,25,18]/[12,25,18] (1_21_4 template, both
#     halves LootTable mss:houses_uncommon) is interacted on each half the
#     scan finds; parsed `ctl container` asserted wholly in the carried
#     houses_uncommon union (17 ids + `enchanted_book`, the
#     enchant_with_levels form of its book entry), >= 2 stacks per half
#     (each half rolls pool1 2..5 + pool2 0..1). Neither half has an air
#     neighbour at chest height (legs5 probe): the front cell holds
#     moss_carpet, and standing in it as-is opens the container (legs5
#     probe2, try A; clearing it is probe2 try B, kept as the retry).
#  F3 (inside leg F's placed volcano, after F2): the volcano's chests are
#     interacted again in the same (y,x,z) order as F2 (their loot is
#     already rolled, so re-interacting re-reads the same roll) until one
#     rolls a rare-only id (in mss:rare/mss:general but not in
#     mss:crystal); that chest cannot be a crystal chest (the volcano's
#     tables are only crystal+rare: start 4 crystal + 1 rare, side_1 1
#     crystal, side_2 1 crystal + 2 rare, 9 single chests in all). Its
#     parsed `ctl container` is asserted >= 3 stacks (rare rolls uniform
#     3..7) wholly in the carried rare+general union (leg E's union,
#     incl. `enchanted_book`).
#  J. `mss:tree_3` (size 2, start template `1_21_0/tree_3` 20x30x21, the
#     only piece: no jigsaw blocks) at the fresh site 0/4000:
#     `minecraft:oak_wood` 0 -> >= 20 (template carries exactly 40).
#  K. `mss:calcite_house` (size 1, start template
#     `1_21_0/calcite_house` 25x48x24, the only piece: no jigsaw blocks) at
#     the fresh site 0/4400: `minecraft:calcite` 0 -> >= 56 (template
#     carries exactly 113).
#  K2 (inside leg K's placed calcite_house): the template's only chest
#     (relative [13,20,18], type=single, LootTable mss:houses_rare; the
#     template's other containers are barrels) is interacted via a
#     passable stand cell (probe: the air cell in front of the chest,
#     spruce_planks below it, opens on the first interact; no floor is
#     set unless the cell below is air, with the legs5 clear-to-air
#     retry kept). Its parsed `ctl container` is asserted >= 6 stacks
#     (pool1 rolls 2..4 + pool2 rolls 4..7, both without an empty entry)
#     wholly in the carried mss:houses_rare union: candle, lantern,
#     clock, compass, name_tag, gold_nugget, string, iron_ingot,
#     gold_ingot, diamond, lapis_lazuli, redstone, redstone_block,
#     book, enchanted_book (its book entries carry enchant_randomly /
#     enchant_with_levels, which yield the enchanted form), golden_apple,
#     experience_bottle, diamond_sword, saddle, enchanted_golden_apple.
#  L. `mss:tree_4` (size 2, start template `1_21_0/tree_4` 21x30x20, the
#     only piece: no jigsaw blocks) at the fresh site 0/4800:
#     `minecraft:oak_wood` 0 -> >= 45 (template carries exactly 90; the
#     legs6 probe measured all 90, and vine 121, in the central 64-box).
#  M. `mss:diorite_house` (size 5, start template `1_21_5/diorite_house`
#     48x48x48) at the fresh site 0/5200: `minecraft:stripped_spruce_wood`
#     0 -> >= 249 in the +-96 footprint volume y[32,319] (the 32^3-box
#     method tiled 6x6 in plan over x[-96,95] z[5104,5295] and 9 deep in
#     y[32,319] — 324 boxes per count). Derived before playing: the
#     start template carries exactly 498 stripped_spruce_wood, and the
#     side/lower pieces (diorite_house_side, _side_2, _lower) carry 0,
#     so the threshold sits at half the start template alone. The
#     before-count proves 0 over the whole y[32,319] volume (the legs6
#     probe measured exactly 498 after).
#  M2 (inside leg M's placed diorite_house): the start template's
#     `mss:houses_uncommon` chest at relative [8,33,28] (type=single,
#     facing south in the template; the template's other two chests are
#     `mss:crystal` at [12,33,38] and [25,33,32]). Chests are scanned in
#     the +-96 volume and interacted via a passable stand cell (legs5/6
#     route shape); a chest is identified as houses_uncommon when it
#     rolls >= 2 stacks wholly in the carried houses_uncommon union with
#     a houses_uncommon-only id (compass rolled in the legs7 probe at
#     -5/217/5184, whose air stand cell -6/217/5184 has spruce_planks
#     below). A crystal-only id (amethyst_shard etc.) marks a crystal
#     chest; an overlap-only roll (iron_ingot/gold_nugget/emerald/
#     diamond) is kept only as a fallback candidate.
#  N. `mss:tree_5` (size 2, start template `1_21_0/tree_5` 25x31x20, the
#     only piece: no jigsaw blocks) at the fresh site 0/5600:
#     `minecraft:oak_wood` 0 -> >= 13 (template carries exactly 26; the
#     legs7 probe measured all 26, podzol 20, moss_block 24).
#  O. `mss:white_house` (size 5, start template `1_21_0/white_house`
#     48x48x48) at the fresh site 0/6000: `minecraft:bone_block`
#     0 -> >= 70 in the +-96 footprint volume y[32,319] (324 32^3 boxes
#     per count, 6x6 in plan over x[-96,95] z[5904,6095], 9 deep).
#     Derived before playing: the start template carries exactly 140
#     bone_block and every side/lower piece (white_house_side,
#     _side_2, _lower, _lower_side) carries 0, so the threshold sits at
#     half the start template alone; bone_block is non-natural and the
#     before-count proves 0 over the whole y[32,319] column (the legs7
#     probe measured exactly 140 after, and spruce_fence 7 -> 244 =
#     237 template + 7 terrain, confirming the signature choice:
#     spruce_fence occurred naturally at the site).
#  P. `mss:tree_6` (size 2, start template `1_21_0/tree_6` 20x28x20, the
#     only piece: no jigsaw blocks) at the fresh site 0/6400:
#     `minecraft:moss_block` 0 -> >= 17. Derived before playing: the
#     palette carries exactly 34 moss_block and 24
#     muddy_mangrove_roots, no oak_wood/oak_log; the legs8 probe measured
#     both 0 before and exactly 34/24 after in the 64-box, so moss_block
#     (the larger count) is the signature at half its template count.
#  Q. `mss:jungle` (size 5, start template `1_21_4/jungle` 48x48x48) at
#     the fresh site 0/6800: `minecraft:stone_bricks` 0 -> >= 112 in the
#     +-96 footprint volume y[32,319] (324 32^3 boxes per count). Derived
#     before playing: the start template carries exactly 225 stone_bricks
#     and every side/top piece (`jungle_east`, `_south`, `_south_east`,
#     `jungle_top`, `_east_top`, `_south_top`, `_south_east_top`) carries
#     0, so the signature is start-only; the legs8 probe measured
#     stone_bricks 0 -> 225 over the full y[32,319] volume (also
#     moss_block 0 -> 2137 = 1047 start + 451 east + 631 south + 8
#     south_east, and jungle_log 0 -> 1423 across all pieces).
#  O2 (inside a fresh leg-O-pattern white_house placement at 0/7200,
#     past leg O's 0/6000 site): the start template's only chest at
#     relative [24,31,29] (type=single, facing east in the template,
#     LootTable mss:houses_uncommon; the template's other containers
#     are barrels and the side pieces carry no chest). Chests are
#     scanned in the +-96 volume and interacted via a passable stand
#     cell (legs5/6/7 route shape; the legs8 probe found the placed
#     chest at -1/250/7194 facing west with the air stand cell
#     -2/250/7194, spruce_planks below, opening on the first interact
#     and rolling 4 stacks wholly in the union). The leg asserts the
#     roll >= 2 stacks wholly in the carried houses_uncommon union
#     (17 ids + `enchanted_book`, as legs G2/I2/M2), identified by a
#     houses_uncommon-only id, with the probe site as fallback.
#  R. `mss:tree_7` (size 2, start template `1_21_0/tree_7` 20x40x20, the
#     only piece: no jigsaw blocks) at the fresh site 0/7600:
#     `minecraft:oak_wood` 0 -> >= 18. Derived before playing: the
#     palette carries exactly 35 oak_wood (moss_block 23, coarse_dirt 44,
#     podzol 21, spruce_fence 22); the legs9 probe measured every
#     candidate 0 before and exactly its template count after in the
#     64-box, so oak_wood (the tree-pattern signature, legs H/J/N) is
#     asserted at >= half its template count.
#  S. `mss:red_sand` (size 5, start template `1_21_5/red_sand` 48x35x48)
#     at the fresh site 0/8000: `minecraft:black_terracotta` 0 -> >= 65
#     in the +-96 footprint volume y[32,319] (324 32^3 boxes per count).
#     Derived before playing: the start template carries exactly 129
#     black_terracotta and its only side piece (`red_sand_side`, via the
#     start template's single jigsaw into `1_side_pool`) carries 0, so
#     the signature is start-only; the legs9 probe measured
#     black_terracotta 0 -> 129 exact over the full y[32,319] volume
#     (also red_sandstone 0 -> 407 = 329 start + 78 side, red_sand
#     0 -> 937 = 743 + 194, packed_mud 0 -> 75 exact,
#     muddy_mangrove_roots 0 -> 141 exact).
#  Q2 (inside leg Q's placed jungle at 0/6800): the start template's
#     `mss:houses_common` double chest at relative [29,27,42]/[29,27,43]
#     (type=left/right, facing east in the template; the template's other
#     pairs are a sparse/empty double at [20,25,42]/[20,25,43] and an
#     abandoned double at [31,27,45]/[32,27,45], plus one crystal single).
#     Chests are scanned in the +-96 volume and each double half is
#     interacted via a passable stand cell (legs5/6/7 route shape; the
#     legs9 probe found the houses_common pair at -20/212/6805
#     (type=right) and -19/212/6805 (type=left) facing south, air stand
#     cells at -20/212/6806 and -19/212/6806 with mud_bricks below,
#     rolling 7 stacks per half wholly in the union with potato /
#     oak_sapling distinctive ids; the abandoned pair rolled
#     rotten_flesh/bone, and the sparse/empty pair had no passable stand
#     cell). A half is identified as houses_common when it rolls >= 2
#     stacks wholly in the carried houses_common union (gold_nugget,
#     potato, bread, apple, book, stick, emerald, oak_sapling; pool rolls
#     uniform 2..4, so >= 2 stacks per half) with a houses_common-only
#     id (potato/book/stick/oak_sapling -- none exists in the jungle's
#     sparse, empty or abandoned tables); an overlap-only roll is kept
#     only as a fallback candidate at the probe-determined sites.
#  Q3 (inside leg Q's placed jungle at 0/6800, after Q2): the start
#     template's `mss:abandoned` double chest at relative [31,27,45] /
#     [32,27,45] (type=left/right, facing north in the template). The
#     legs9 and legs10 probes found the pair at -22/212/6807 and
#     -22/212/6808 (facing east under the sampled rotation) with air
#     stand cells at -21/212/6807 and -21/212/6808. Both halves are
#     interacted via their stand cells (Q2 may already have rolled
#     them; re-interacting re-reads the same roll, the legs F3
#     precedent) and each parsed `ctl container` is asserted >= 2
#     stacks (pool1 rolls uniform 2..5 + pool2 rolls 1, so >= 3
#     entries roll) wholly in the carried mss:abandoned union:
#     rotten_flesh, bone, string, arrow, gunpowder, spider_eye,
#     iron_nugget, gold_nugget, iron_ingot, emerald, iron_sword.
#  T. `mss:tree_8` (size 2, start template `1_21_0/tree_8` 20x40x20, the
#     only piece: no jigsaw blocks) at the fresh site 0/8400:
#     `minecraft:oak_wood` 0 -> >= 29. Derived before playing: the
#     palette carries exactly 58 oak_wood (moss_block 20, spruce_fence
#     26, spruce_slab 25, cobblestone 50, coarse_dirt 34, podzol 14);
#     the legs10 probe measured every candidate 0 before and exactly
#     its template count after in the 64-box, so oak_wood (the
#     tree-pattern signature, legs H/J/N/R) is asserted at >= half its
#     template count.
#  U. `mss:large_tower` (size 5, start template `1_21_9/large_tower`
#     48x48x48) at the fresh site 0/8800: `minecraft:stripped_oak_wood`
#     0 -> >= 137 in the +-96 footprint volume y[32,319] (324 32^3
#     boxes per count). Derived before playing: the start template
#     carries exactly 273 stripped_oak_wood, and the top piece
#     (`1_21_9/large_tower_top`, via the start template's up jigsaw)
#     and every side/lower piece (`large_tower_side`, `_side_2`,
#     `_lower`, `_lower_2`) carry 0, so the signature is start-only;
#     the legs10 probe measured stripped_oak_wood 0 -> 273 exact over
#     the full y[32,319] volume (also stripped_spruce_wood
#     0 -> 1228 = 423 start + 805 top, spruce_trapdoor 0 -> 253 =
#     222 + 20 + 11, stone_bricks 0 -> 120 = 85 + 35).
#  V. `mss:mangrove` (size 2, start template `1_21_4/mangrove`
#     32x48x40, one up-jigsaw into `1_21_0/mangrove_top` 32x20x40) at the
#     fresh site 0/9200: `minecraft:mangrove_roots` 0 -> >= 59 in the
#     64-box y[32,319]. Derived before playing: the start template
#     carries exactly 118 mangrove_roots and the top piece 5 more
#     (123 assembled); the legs11 probe measured every candidate 0
#     before and exactly its template count after in the 64-box
#     (gray_terracotta 67 start-only, mangrove_log 89 = 31 + 58,
#     muddy_mangrove_roots 38, mangrove_leaves 1212 = 70 + 1142), with
#     the centre column top grass_block at y98 before the place.
#  W. `mss:muddy_water_hole` (size 5, start template
#     `1_21_0/muddy_water_hole` 48x48x48, three jigsaws into the top
#     piece and two side pieces) at the fresh site 0/9600:
#     `minecraft:black_terracotta` 0 -> >= 378 in the +-96 footprint
#     volume y[32,319] (324 32^3 boxes per count). Derived before
#     playing: the start template carries exactly 755
#     black_terracotta, the top piece 55, side_1 147 and side_2 51
#     (1008 assembled); the legs11 probe measured every candidate 0
#     before over the full volume and exactly those assembled counts
#     after (soul_soil 602 = 394 + 54 + 121 + 33, packed_mud 607 =
#     330 + 30 + 191 + 56), centre column top birch_leaves at y71
#     before the place.
#  U2 (inside leg U's placed large_tower at 0/8800): the start
#     template's `mss:crystal` singles at relative [12,21,20]
#     (placed -12/252/8796: no passable stand cell in the legs11
#     probe, skipped), [12,30,23] (placed -12/261/8799, air stand
#     cell -12/261/8797 with oak_planks below; probe rolled 11 stacks
#     incl. tinted_glass) and [12,46,15] (placed -12/277/8791, air
#     stand cell -11/277/8791 with air below, floor set; probe rolled
#     11 stacks incl. experience_bottle). All 23 placed chests are
#     the 23 template chests under the exact translation
#     (tx-24, ty+231, tz+8776) with facings preserved (derived from
#     the template NBT and the legs11 probe scan), so a crystal
#     single is identified by that template mapping; singles are
#     tried in probe order and the first whose parsed `ctl
#     container` rolls >= 4 stacks (crystal pools roll 3..5 + 1..2)
#     wholly in the carried crystal union (leg F2's union) is the
#     ride (a crystal-only id -- amethyst_shard, amethyst_block,
#     tinted_glass, experience_bottle, spyglass, lapis_lazuli or
#     echo_shard, none in the tower's rare/houses_uncommon tables --
#     is logged when it rolls but not required, since loot rolls
#     are sequential-RNG dependent: the probe roll at -12/261/8799
#     carried tinted_glass, the first main attempt overlap-only ids).
#  U3 (inside leg U's placed large_tower): the start template's
#     `mss:rare` double at relative [13,25,20]/[13,25,21] (placed
#     -11/256/8796 left / -11/256/8797 right; the legs11 probe opened
#     the left half from the air stand cell -11/256/8795, oak_planks
#     below, rolling 10 stacks {diamond_boots, diamond_helmet,
#     gold_ingot, iron_boots, iron_chestplate, netherite_scrap}; the
#     right half's first passable neighbour air cell at -9/256/8797
#     is masked by a spruce_trapdoor, so the leg tries every passable
#     stand cell for the right half and asserts it only if one opens
#     it). Each asserted half rolls >= 3 stacks (rare rolls uniform
#     3..7) wholly in the carried mss:rare union (27 ids + the
#     enchanted_book form of its book entry, leg E's rare list).
#  U4 (inside leg U's placed large_tower): one start-template
#     `mss:houses_uncommon` double at relative [11,37,17]/[11,37,18]
#     (placed -13/268/8793 left / -13/268/8794 right, air stand cells
#     -12/268/8793 and -12/268/8794 with oak_planks below; the legs11
#     probe rolled 7 stacks on the left {bread, clock, cooked_chicken,
#     iron_ingot, leather_chestplate} and 12 on the right {bread,
#     charcoal, compass, cooked_chicken, golden_apple,
#     gold_nugget}). Both halves are interacted via their stand cells
#     and each parsed `ctl container` asserted >= 2 stacks (pool1
#     rolls 2..5 + pool2 0..1, so >= 2) wholly in the carried
#     houses_uncommon union (17 ids + `enchanted_book`, as legs
#     G2/I2/M2/O2), as leg Q3 asserts both halves.
#  U5/U6/U7 (inside leg U's placed large_tower, right after U4): the
#     start template's storage barrels, identified by the legs18 probe
#     under the exact placed translation (-24,+231,+8776) (legs11):
#     `mss:stash` barrel at relative [11,31,21] placed -13/262/8797
#     (air stand cell -12/262/8797, air below — the harness sets its
#     stone floor; probe rolled 14 stacks incl. stash-only ender_pearl);
#     `mss:sparse` barrel at relative [18,30,23] placed -6/261/8799
#     (air stand cell -7/261/8799, stripped_oak_wood below; probe rolled
#     4 stacks {apple, bone, bread}); `mss:junk` barrel at relative
#     [17,31,15] placed -7/262/8791 facing south (air stand cell
#     -8/262/8791, barrel below; probe rolled 6 stacks {bone, stick}).
#     Unions derived from the carried tables: stash = bread,
#     cooked_porkchop, iron_ingot, gold_ingot, coal, arrow, torch,
#     emerald, lapis_lazuli, ender_pearl, potion, diamond, name_tag,
#     golden_apple, book, `enchanted_book` (its book entry carries
#     enchant_with_levels), iron_sword (pool0 rolls 3..5 + pool1 0..1,
#     so >= 3 stacks); sparse = bread, apple, coal, iron_nugget, torch,
#     string, bone, flint, gold_nugget, iron_ingot, emerald (rolls
#     uniform 2..4, so >= 2 stacks); junk = rotten_flesh, bone, stick,
#     gravel, string, gunpowder, coal, iron_nugget (rolls uniform 1..3,
#     so >= 1 stack).
#  V2 (inside leg V's placed mangrove at 0/9200, right after leg V): the
#     start template's `mss:houses_rare` single at relative [13,42,13]
#     (facing south, type=single in the template; legs12 probe placed it
#     at -3/228/9193 facing south, black_bed at -x, air at +x/+z on
#     mangrove_wood below, stripped_mangrove_wood at -z -- the exact
#     template neighbourhood -- and rolled 16 stacks incl. candle via
#     the air stand cell -2/228/9193). The leg interacts that single via
#     its passable stand cell and asserts >= 6 stacks (pool1 rolls
#     2..4 + pool2 rolls 4..7, neither with an empty entry) wholly in
#     the carried mss:houses_rare union (leg K2's union, incl.
#     `enchanted_book`, the enchanted form of its book entries); a
#     houses_rare-only id (candle, lantern, name_tag, redstone_block,
#     enchanted_golden_apple) is logged when it rolls but not required,
#     since the chest is identified by the probe's template mapping.
#  X. `mss:palm_island` (size 2, start template `1_21_5/palm_island`
#     14x38x13, single piece) at the fresh site 0/10000:
#     `minecraft:cobblestone` 0 -> >= 32 in the 64-box y[32,319].
#     Derived before playing: the palette carries exactly 64
#     cobblestone (moss_block 49 is terrain at the site -- 13 before,
#     62 after in the legs12 probe -- so it is rejected as a signature;
#     jungle_wood 0 -> 18, spruce_stairs 0 -> 20, dead_bubble_coral_block
#     0 -> 16 also exact in the probe). cobblestone is asserted at
#     >= half its template count, 0 before in the 64-box, centre column
#     top grass_block at y78 before the place in the probe.
#  Y. `mss:small_pond` (size 1, start template `1_21_0/small_pond`
#     20x40x20, single piece) at the fresh site 0/10400:
#     `minecraft:coarse_dirt` 0 -> >= 16 in the 64-box y[32,319].
#     Derived before playing: the palette carries exactly 31
#     coarse_dirt (large_fern 26, podzol 19, sugar_cane 9, farmland 8,
#     wheat 8, spruce_fence 6 -- every candidate 0 before and exact
#     after in the legs12 probe, centre column top water at y62
#     before the place), so coarse_dirt (the largest candidate) is
#     asserted at >= half its template count, 0 before.
#
#  Z. `mss:castle_tower` (size 1, start template `1_21_9/castle_tower`
#     29x48x31, one up-jigsaw into `1_21_0/castle_tower_top` 29x15x31) at the
#     fresh site 0/10800: `minecraft:stripped_dark_oak_wood` 0 -> >= 88 in the
#     64-box y[32,319]. Derived before playing: the start palette carries
#     exactly 176 stripped_dark_oak_wood and the top piece carries 0, so the
#     signature is start-only at half its count; the legs13 probe measured
#     every candidate 0 before (andesite terrain excepted) and exact template
#     counts after (moss_block 392, stone_brick_stairs 229 = 174+55 top,
#     smooth_stone_slab 123, cobblestone 646 = 643+3), centre column top
#     water at y62 before, green_wool at y247 after (top piece attached).
#  Z2 (inside leg Z's placed castle_tower, right after Z): the top
#     piece's `mss:castle_tower_top` single chest at relative [16,0,14]
#     in `1_21_0/castle_tower_top` (verified from the template NBT; the
#     start template's chests are houses_uncommon). The legs18 probe
#     placed it at -2/236/10801 facing west, air stand cell
#     -3/236/10801 (cobblestone below), rolling 5 stacks
#     {diamond_sword, gold_ingot, iron_chestplate} wholly in the carried
#     castle_tower_top union: 24 literal ids + `enchanted_book` (its book
#     entry carries enchant_with_levels). The single pool rolls uniform
#     3..6, so >= 3 stacks required.
#  AA. `mss:small_tower` (size 1, start template `1_21_0/small_tower`
#     33x48x38, single piece: no jigsaw blocks) at the fresh site 0/11200:
#     `minecraft:oak_wood` 0 -> >= 24 in the 64-box y[32,319]. Derived before
#     playing: the palette carries exactly 48 oak_wood (moss_block 74,
#     mossy_cobblestone 47, stone_bricks 36); the legs13 probe measured
#     every candidate 0 before (stone/andesite terrain excepted) and exact
#     counts after, centre column top water at y62 before, moss_block at
#     y149 after. oak_wood (the tree-pattern signature, legs H/J/N/R/T) is
#     asserted at >= half its template count.
#  AB (inside leg AA's placed small_tower, right after AA): the start
#     template's `mss:houses_rare` single at relative [26,37,17] (facing
#     west, type=single; the template's other chest is `mss:rare` at
#     [24,12,30]). The legs13 probe placed it at -10/169/11201 facing east
#     with an air stand cell at -9/169/11201 (stone_bricks below) and rolled
#     19 stacks wholly in the houses_rare union; the rare chest at
#     -8/144/11188 rolled diamond/gold ids. The leg interacts the probed
#     single via its stand cell and asserts >= 6 stacks (pool1 rolls 2..4 +
#     pool2 rolls 4..7, neither with an empty entry) wholly in the carried
#     mss:houses_rare union (leg K2/V2's union, incl. `enchanted_book`); a
#     houses_rare-only id vs the tower's rare chest (candle, lantern, clock,
#     compass, name_tag, redstone, redstone_block, experience_bottle,
#     enchanted_golden_apple) is logged when it rolls but not required,
#     since the chest is identified by the probe mapping. The castle_tower
#     houses_uncommon chests are the fallback ride only if this chest cannot
#     be opened (probe: it opens, so the fallback was not used).
#  AC. `mss:castle_ruin` (size 1, start template `1_21_0/castle_ruin`
#     40x35x43, single piece: 0 jigsaw blocks) at the fresh site 0/11600:
#     `minecraft:stone_bricks` 0 -> >= 47 in the 64-box y[32,319]. Derived
#     before playing: the palette carries exactly 94 stone_bricks
#     (stone_brick_wall 45, cobblestone_stairs 30, cracked_stone_bricks 15,
#     mossy_cobblestone 15, spruce_trapdoor 20, tuff 432); the legs14 probe
#     measured every candidate 0 before (andesite terrain excepted) and
#     exact template counts after, centre column top snow at y68 before,
#     grass_block at y218 after. stone_bricks is asserted at >= half.
#  AD. `mss:birch_river` (size 2, start template `1_21_0/birch_river`
#     35x35x33, single piece: 0 jigsaw blocks, no containers) at the fresh
#     site 0/12000: `minecraft:birch_wood` 0 -> >= 61 in the 64-box
#     y[32,319]. Derived before playing: the palette carries exactly 122
#     birch_wood (birch_fence 46, birch_log 26, cobblestone 534,
#     moss_block 459, coarse_dirt 320, dead_bubble_coral_block 107,
#     birch_leaves 909); the legs14 probe measured every candidate 0 before
#     (gravel/andesite terrain excepted) and exact counts after, centre
#     column top snow at y98 before, water at y194 after. birch_wood is
#     asserted at >= half its template count.
#  AE (inside leg AC's placed castle_ruin, right after AC): the start
#     template's `mss:crystal` singles at relative [10,20,18] and
#     [14,30,24] (both facing north, type=single). The legs14 probe placed
#     them at -10/217/11597 (air stand cell -11/217/11597, short_grass
#     below, 16 stacks wholly in the crystal union) and -6/227/11603 (air
#     stand cell -5/227/11603, stone_bricks below, 18 stacks wholly in the
#     union). The leg interacts the probed -6/227/11603 single via its stand
#     cell and asserts >= 4 stacks (pool1 rolls 3..5 + pool2 rolls 1..2, no
#     empty entry) wholly in the carried mss:crystal union (13 ids, no book
#     entry; legs F2/U2's union).
#  AF. `mss:cherry_river` (size 2, start template `1_21_0/cherry_river`
#     31x38x31, single piece: 0 jigsaw blocks, NO containers — the template
#     carries no block entities at all, jar-verified) at the fresh site
#     0/12400: `minecraft:cherry_wood` 0 -> >= 43 in the 64-box y[32,319].
#     Derived before playing: the palette carries exactly 86 cherry_wood
#     (cherry_log 7, moss_block 992, cobblestone 456, cherry_leaves 416,
#     dead_bubble_coral_block 53, nether_brick_fence 14, bamboo 136); the
#     legs15 probes measured every candidate 0 before (stone terrain
#     excepted) and exact template counts after, centre column top snow at
#     y147 before, water at y243 after (the template lands high: y224..255,
#     all inside the box). cherry_wood is asserted at >= half its count.
#  AG. `mss:frozen_pond` (size 2, start template `1_21_0/frozen_pond`
#     36x38x35, single piece: 0 jigsaw blocks, NO containers) at the fresh
#     site 0/12800: `minecraft:snow_block` 0 -> >= 549 in the 64-box y[32,319].
#     Derived before playing: the palette carries exactly 1098 snow_block
#     (ice 65, spruce_wood 28, cyan_terracotta 10, mossy_cobblestone 22,
#     cobblestone_wall 61, cobblestone 756); the legs15 probes measured every
#     candidate 0 before (snow/snowy terrain and stone excepted — 0 in the
#     box for snow_block itself) and exact counts after, centre column top
#     snow at y118 before, ice at y238 after (template at y224..255).
#     snow_block is asserted at >= half its template count. Because neither
#     AF nor AG templates carry a chest/barrel (jar-verified; the probe's
#     in-game container scan of both placed volumes also found 0), the
#     slice's loot ride is on leg AH's template instead.
#  AH. `mss:nether_portal` (size 1, start template `1_21_0/nether_portal`
#     35x27x25, single piece: 0 jigsaw blocks) at the fresh site 0/13200:
#     `minecraft:netherrack` 0 -> >= 122 in the 64-box y[32,319]. Derived
#     before playing: the palette carries exactly 244 netherrack
#     (warped_wart_block 51, nether_wart_block 30, obsidian 10, lava 8,
#     warped_stem 11, moss_block 627, cobblestone 306, spawner 4); the
#     legs15 probe measured every candidate 0 before (grass_block terrain
#     excepted) and exact template counts after (all at y160..191), centre
#     column top ice at y62 before, tall_grass at y174 after. netherrack is
#     asserted at >= half its template count.
#  AI (inside leg AH's placed nether_portal, right after AH): the start
#     template's three loot chests — `mss:rare` at relative [11,17,12],
#     `mss:houses_uncommon` at [26,17,7], `mss:houses_common` at [29,17,16]
#     (all facing north, type=single). The legs15 probe placed them at
#     -5/174/13191 (facing south; 5 stacks {coal, compass} via the
#     short_grass stand cell at -4/174/13191), 0/174/13206 (facing west;
#     4 stacks {golden_apple, iron_helmet} via the air stand cell at
#     -1/174/13206) and 4/174/13188 (facing west; 3 stacks {apple, bread}
#     via the air stand cell at 3/174/13188, moss_block below). The leg
#     interacts the probed houses_common single at 4/174/13188 via its stand
#     cell and asserts >= 2 stacks (rolls uniform 2..4, no empty entry)
#     wholly in the carried mss:houses_common union: gold_nugget, potato,
#     bread, apple, book, stick, emerald, oak_sapling (8 ids; the carried
#     book entry has no enchant modifier, so there is no enchanted form —
#     legs Q2's union). A houses_common-only id (potato/book/stick/
#     oak_sapling) is logged when it rolls but not required, since the
#     chest is identified by the probe mapping.
#
#  AJ. `mss:leaf_hollow` (structure JSON size 2; start template
#     `1_21_5/leaf_hollow` 48x30x48, 3 jigsaw blocks into the side pools) at
#     the fresh site 0/13600: `minecraft:oak_wood` 0 -> >= 15 and
#     `minecraft:moss_block` 0 -> >= 252 in the +-96 footprint volume
#     y[32,319] (324 32^3 boxes per count). Derived before playing: the
#     start palette carries exactly 30 oak_wood and 503 moss_block; the
#     side pieces carry 29+64 oak_wood and 108+60+73 moss_block (123 and
#     744 assembled); the legs16 probe measured both 0 before and exactly
#     123/744 after (also mud 0 -> 1448, tuff 0 -> 2113, stone delta +13035
#     = the four templates' stone sum), centre column top snow at y68
#     before, moss_block at y153 after. Thresholds sit at half the start
#     template alone, so they hold whichever pieces attach.
#  AK (inside leg AJ's placed leaf_hollow, right after AJ): the start
#     template's `mss:houses_uncommon` single at relative [38,12,42]
#     (the `mss:crystal` single at [37,13,6] is also carried, but the
#     legs16 probe found its placed copies have no passable stand cell
#     (-18/153/13586 in water/stone, -23/155/13572 bed-masked) or a
#     sign-masked one (-20/157/13575), so the ride moved in-slice to the
#     HU chest the probe opened at 18/152/13585 facing west, air stand
#     cell 19/152/13585 (deepslate below), 8 stacks wholly in the union).
#     The leg asserts >= 2 stacks (pool1 rolls uniform 2..5) wholly in
#     the carried mss:houses_uncommon union (17 ids + enchanted_book,
#     legs G2/I2/M2/O2's union); a HU-only id is logged when it rolls.
#  AL. `mss:spruce_huts` (size 2, start template `1_21_5/spruce_huts`
#     32x38x31, single piece: 0 jigsaw blocks) at the fresh site 0/14000:
#     `minecraft:snow_block` 0 -> >= 778 in the 64-box y[32,319]. Derived
#     before playing: the palette carries exactly 1556 snow_block
#     (spruce_stairs 154, cobblestone 371, spruce_wood 30, packed_ice 19);
#     the legs16 probe measured every candidate 0 before (oak_planks 8
#     terrain -> 68, so rejected) and exact counts after, centre column
#     top snow at y80 before, snow at y225 after. snow_block is asserted
#     at >= half its template count.
#  AM (inside leg AL's placed spruce_huts, right after AL): one of the
#     template's four `mss:general` barrels at relative [27,18,9]; the
#     legs16 probe placed it at -12/225/14006 facing north, air stand
#     cell -11/225/14006 (oak_planks below), rolling 7 stacks wholly in
#     the union. The leg asserts >= 3 stacks (pool1 rolls uniform 1..3 +
#     pool2 uniform 2..4, no empty entry in either) wholly in the carried
#     mss:general union: iron_ingot, iron_nugget, emerald, gold_nugget,
#     bread, apple, coal, torch, string, arrow, gold_ingot, book,
#     enchanted_book (its book entry carries enchant_with_levels),
#     golden_apple, diamond.
#
#  AN. `mss:taiga` (size 2, start template `1_21_9/taiga` 45x48x42 with
#     one up-jigsaw into `1_21_0/taiga_top` 45x10x42) at the fresh site
#     0/14400: `minecraft:packed_ice` 0 -> >= 51 and
#     `minecraft:spruce_log` -> >= 76 in the 64-box y[32,319], polled
#     readback. Derived before playing (tools/nbt.py palette counts
#     re-derived by legs17): the start palette carries exactly 101
#     packed_ice and 152 spruce_log (snow_block 6350, cobblestone 114,
#     cobbled_deepslate 88); the top piece carries 0 of either, so the
#     assembled signature is the start template's alone. The legs17
#     probe measured packed_ice 0 -> 101, snow_block 0 -> 6350,
#     cobblestone 0 -> 114 and cobbled_deepslate 0 -> 88 over the full
#     +-96 volume (every placed signature block inside the 64-box,
#     y192..255), spruce_log 67 terrain -> 219 in +-96 (all 152 template
#     logs inside the 64-box), centre column top snow at y87 before,
#     snow at y231 after. packed_ice thresholds sit at half the start
#     template. `ctl find-block packed_ice 48` from the anchor reads 0
#     (the template lands at y224..255, outside the 48-radius), so the
#     leg corroborates with a find-block read from inside the placed
#     template after its box-count poll.
#  AO (inside leg AN's placed taiga, right after AN): the start
#     template's `mss:abandoned` single at relative [18,32,11]; the
#     legs17 probe placed it at 4/225/14409 facing south, air stand
#     cell 5/225/14409 (stone below), rolling 14 stacks incl.
#     abandoned-only ids (rotten_flesh, bone, gunpowder). The leg
#     asserts >= 3 stacks (pool1 rolls uniform 2..5 + pool2 rolls 1,
#     no empty entry in either) wholly in the carried mss:abandoned
#     union: rotten_flesh, bone, string, arrow, gunpowder, spider_eye,
#     iron_nugget, gold_nugget, iron_ingot, emerald, iron_sword. The
#     probe also opened both rare singles, all three general barrels
#     and all four houses_common halves wholly in their unions; the
#     decorated pot at relative [29,38,21] answered screen "playing"
#     with ctl container "no container there", so no ride is claimed
#     on it.
#
# `mss:arena` is deliberately not a leg: `/place structure mss:arena` answers
# "Failed to place structure" at every site/height probed (evidence/mss/
# probe3.log, probe4.log, probe5.log), so the arena family is recorded
# blocked(piece_limited-assemble-returns-none) in notes.md, not claimed.
#
# Control leg (`GAME=$CONTROL_GAME`, the same Nightly without the package):
# the tree place is refused (`There is no structure with type
# "mss:tree_1"`) and leg A fails -> FAIL + EXIT:1.
# SELFTEST=structure (or 1, the generic inversion) inverts leg A (asserts the moss is absent after a
# successful place) -> FAIL + EXIT:1.
#
# Headless parsed counts only: no screenshot oracle is claimed.
set -Eeuo pipefail
trap 'echo "FAILED at line $LINENO: $BASH_COMMAND" >&2' ERR

E2E_HERE=$(cd "$(dirname "$0")" && pwd)
CLONE=${CLONE:-$(cd "$(dirname "$0")/.." && pwd)}
PORT=${PORT:-$CLONE}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mss}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/7ec3f5b/mss/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/7ec3f5b/mss/horizon-client}
CONTROL_GAME=${CONTROL_GAME:-/home/adlf/.cache/horizon-e2e/7ec3f5b/control/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-13-7ec3f5b/.local/horizon-client/26.3}}
SELFTEST=${SELFTEST:-0}
LEG=${LEG:-e2e}
if [ "$GAME" = "$CONTROL_GAME" ]; then LEG=e2e-control; fi
case "$SELFTEST" in 0|"") ;; *) LEG=e2e-selftest ;; esac
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mss-$LEG.sock}

for f in "$CTL" "$GAME"; do
    [ -x "$f" ] || { echo "missing binary: $f" >&2; exit 1; }
done
[ -d "$RES/assets" ] || { echo "missing prepared resources: $RES" >&2; exit 1; }

mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/$LEG.log}
exec > >(tee "$LOG") 2>&1

SCRATCH=$(mktemp -d "${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}"/mss-$LEG.XXXXXX)
export HORIZON_HOME=$SCRATCH/home
export HORIZON_LAUNCHER_HOME=$SCRATCH/launcher
export XDG_DATA_HOME=$SCRATCH/data
export XDG_CONFIG_HOME=$SCRATCH/config
export HORIZON_NO_AUDIO=1
mkdir -p "$HORIZON_HOME" "$XDG_DATA_HOME" "$XDG_CONFIG_HOME"
cd "$SCRATCH"
rm -f "$SOCK"

ctl() { "$CTL" --socket "$SOCK" "$@"; }
fail() { echo "FAIL: $*" >&2; exit 1; }
say() { echo "== $* =="; }
count() { ctl find-block "$1" 48 | jq -r '.count'; }
box_count() { # block ax az: sum over 64x64 footprint, y[32,319], in 32^3 boxes
    local block=$1 ax=$2 az=$3 total=0 bx bz y1 c
    for bx in $((ax - 32)) "$ax"; do
        for bz in $((az - 32)) "$az"; do
            for y1 in 32 64 96 128 160 192 224 256 288; do
                c=$(ctl blocks "$bx" "$y1" "$bz" $((bx + 31)) $((y1 + 31)) $((bz + 31)) | jq -r --arg b "minecraft:$block" '.counts[$b] // 0')
                total=$((total + c))
            done
        done
    done
    echo "$total"
}

wide_count() { # block ax az half: sum over [ax-half,ax+half) x [az-half,az+half), y[32,319]
    local block=$1 ax=$2 az=$3 half=$4 total=0 bx bz y1 c
    bx=$((ax - half))
    while [ "$bx" -lt $((ax + half)) ]; do
        bz=$((az - half))
        while [ "$bz" -lt $((az + half)) ]; do
            for y1 in 32 64 96 128 160 192 224 256 288; do
                c=$(ctl blocks "$bx" "$y1" "$bz" $((bx + 31)) $((y1 + 31)) $((bz + 31)) | jq -r --arg b "minecraft:$block" '.counts[$b] // 0')
                total=$((total + c))
            done
            bz=$((bz + 32))
        done
        bx=$((bx + 32))
    done
    echo "$total"
}

centre_top() { # x z label: highest non-air block in the centre column (slice-9 lesson)
    local x=$1 z=$2 y blk
    for y in $(seq 319 -1 32); do
        blk=$(ctl block "$x" "$y" "$z" | jq -r '.block // ""')
        case "$blk" in
            minecraft:air|minecraft:cave_air|minecraft:void_air|"") ;;
            *) echo "CENTRE_TOP $3 at $x $y $z = $blk"; return 0 ;;
        esac
    done
    echo "CENTRE_TOP $3 at $x ? $z = (all air y[32,319])"
}

finish() {
    local status=$?
    ctl quit >/dev/null 2>&1 || true
    sleep 1
    rm -rf "$SCRATCH" || true
    echo "E2E EXIT:$status"
}
trap finish EXIT

say "leg $LEG: $GAME"
rm -f "$SOCK"
ctl launch --game "$GAME" --headless --resources "$RES" --no-pause >/dev/null
[ -S "$SOCK" ] || fail "the game did not start: no socket at $SOCK"
echo "release: $(ctl hello | jq -r '.release')"

ctl open MssWorld 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null

site() { # x z: force-load a box around the anchor and stand at it
    ctl command "forceload remove all" >/dev/null
    local fl
    fl=$(ctl command "forceload add $(($1 - 40)) $(($2 - 40)) $(($1 + 40)) $(($2 + 40))" | jq -r '.chat | join("\n")')
    echo "$fl"
    echo "$fl" | grep -q 'force loaded' || fail "the site at $1 $2 was not force-loaded"
    ctl tp "$1" 100 "$2" >/dev/null
    ctl wait 40 >/dev/null
}

far_site() { # x z: probe3-style settle for the far legs (AF/AG/AH): widen the
    # forceload to +-80, command-tp, settle, then poll (bounded) until the
    # anchor column at y50 (underground at all three far sites; the nether
    # surface is y62, so y100 is legitimately air there) reads non-air —
    # legs15-probe1 and the first legs15 main
    # run raced far chunk generation at z>=12400 (all-air reads, vacuous
    # before-counts), which probe2/probe3 did not (command tp + longer waits).
    ctl command "forceload add $(($1 - 80)) $(($2 - 80)) $(($1 + 80)) $(($2 + 80))" >/dev/null
    ctl command "tp @s $1 100 $2" >/dev/null
    ctl wait 200 >/dev/null
    local i blk=minecraft:air
    for i in $(seq 1 60); do
        blk=$(ctl block "$1" 50 "$2" | jq -r '.block // ""')
        if [ "$blk" != "minecraft:air" ] && [ -n "$blk" ]; then break; fi
        ctl wait 20 >/dev/null
    done
    echo "far_site $1 $2 readiness: block at $1 50 $2 = $blk after $i poll(s)"
    [ "$blk" != "minecraft:air" ] || fail "far_site $1 $2: chunks never generated (block reads still air after the readiness poll)"
}

place() { # id x z: place at the requested anchor and settle
    REPLY=$(ctl command "place structure mss:$1 $2 100 $3" | jq -r '.chat | join("\n")')
    echo "place $1 reply: $REPLY"
    ctl wait 60 >/dev/null
    ctl tp "$2" 100 "$3" >/dev/null
    ctl wait 20 >/dev/null
}

# ---------------------------------------------------------------- leg A: tree_1
say "A. tree_1: count moss_block at the anchor before and after the place"
site 0 0
BEFORE_MOSS=$(box_count moss_block 0 0)
echo "before: moss_block=$BEFORE_MOSS"
[ "$BEFORE_MOSS" = 0 ] || fail "moss_block was already in the tree_1 box before the place"
place tree_1 0 0
echo "$REPLY" | grep -q 'Generated structure "mss:tree_1" at 0, 100, 0' \
    || fail "the engine did not place mss:tree_1 at the anchor: $REPLY"
MOSS=$(box_count moss_block 0 0)
echo "after: moss_block=$MOSS (start template 1_21_0/tree_1 carries 44)"
if [ "$SELFTEST" != 0 ]; then
    SELFTEST_MARKER="(selftest: must fail)"; [ "$SELFTEST" = 1 ] && SELFTEST_MARKER="(selftest, must fail)"
    [ "$MOSS" = 0 ] || fail "SELFTEST: the tree is in the box, so the assertion is alive (moss_block=$MOSS) $SELFTEST_MARKER"
else
    [ "$MOSS" -ge 10 ] || fail "mss:tree_1 placed at 0 100 0 but only $MOSS moss_block blocks are in range (threshold >= 10 of the template's 44)"
fi

# ---------------------------------------------------------------- leg B: mushroom
say "B. mushroom: mycelium and red_mushroom_block at the anchor"
site 0 500
BEFORE_MYC=$(box_count mycelium 0 500)
BEFORE_RED=$(box_count red_mushroom_block 0 500)
echo "before: mycelium=$BEFORE_MYC red_mushroom_block=$BEFORE_RED"
[ "$BEFORE_MYC" = 0 ] && [ "$BEFORE_RED" = 0 ] \
    || fail "a mushroom signature was already in the box before the place"
place mushroom 0 500
echo "$REPLY" | grep -q 'Generated structure "mss:mushroom" at 0, 100, 500' \
    || fail "the engine did not place mss:mushroom at the anchor: $REPLY"
MYC=$(box_count mycelium 0 500)
RED=$(box_count red_mushroom_block 0 500)
echo "after: mycelium=$MYC red_mushroom_block=$RED (start template 1_21_4/mushroom carries 323 and 175)"
[ "$MYC" -ge 100 ] || fail "mss:mushroom placed but only $MYC mycelium blocks are in range (threshold >= 100 of the template's 323)"
[ "$RED" -ge 50 ] || fail "mss:mushroom placed but only $RED red_mushroom_block blocks are in range (threshold >= 50 of the template's 175)"

# ---------------------------------------------------------------- leg C: desert_well
say "C. desert_well: mangrove_roots at the anchor"
site 0 900
BEFORE_ROOTS=$(box_count mangrove_roots 0 900)
echo "before: mangrove_roots=$BEFORE_ROOTS"
[ "$BEFORE_ROOTS" = 0 ] || fail "mangrove_roots was already in the desert_well box before the place"
place desert_well 0 900
echo "$REPLY" | grep -q 'Generated structure "mss:desert_well" at 0, 100, 900' \
    || fail "the engine did not place mss:desert_well at the anchor: $REPLY"
ROOTS=$(box_count mangrove_roots 0 900)
echo "after: mangrove_roots=$ROOTS (start template 1_21_5/desert_well carries 204)"
[ "$ROOTS" -ge 50 ] || fail "mss:desert_well placed but only $ROOTS mangrove_roots blocks are in range (threshold >= 50 of the template's 204)"

# ---------------------------------------------------------------- leg D: refusal
say "D. an unknown id is refused by name"
REFUSED=$(ctl command "place structure mss:not_a_structure 0 100 0" | jq -r '.chat | join("\n")')
echo "place reply: $REFUSED"
echo "$REFUSED" | grep -q 'There is no structure with type "mss:not_a_structure"' \
    || fail "mss:not_a_structure was not refused by name"

# ------------------------------------------------- leg E: desert_pyramid + chest
say "E. desert_pyramid: sandstone in the sampled-height volume, then chest loot"
ctl command "forceload add -64 1264 64 1360" >/dev/null
ctl tp 0 150 1296 >/dev/null
ctl wait 30 >/dev/null
scan_volume() { # $1 = collect chests (1) or not (0); sets PYR_TOTAL (and CHESTS)
    local bx bz y1 c
    PYR_TOTAL=0
    CHESTS=""
    for bx in -32 0; do
        for bz in 1264 1296; do
            for y1 in 96 128 160 192 224 256 288; do
                local resp
                resp=$(ctl blocks "$bx" "$y1" "$bz" $((bx + 31)) $((y1 + 31)) $((bz + 31)))
                c=$(echo "$resp" | jq -r '.counts["minecraft:sandstone"] // 0')
                PYR_TOTAL=$((PYR_TOTAL + c))
                if [ "$1" = 1 ]; then
                    local found
                    found=$(echo "$resp" | jq -r '.blocks[]? | select(.[3] | startswith("minecraft:chest")) | "\(.[0]) \(.[1]) \(.[2]) \(.[3])"' | tr '\n' ';')
                    if [ -n "$found" ]; then CHESTS="$CHESTS$found"; fi
                fi
            done
        done
    done
}
scan_volume 0
BEFORE_PYR=$PYR_TOTAL
echo "before: sandstone in the pyramid volume=$BEFORE_PYR (volume x[-32,31] z[1264,1327] y[96,319])"
[ "$BEFORE_PYR" = 0 ] || fail "sandstone was already in the desert_pyramid volume before the place ($BEFORE_PYR)"
place desert_pyramid 0 1300
echo "$REPLY" | grep -q 'Generated structure "mss:desert_pyramid" at 0, 100, 1300' \
    || fail "the engine did not place mss:desert_pyramid at the anchor: $REPLY"
ctl wait 60 >/dev/null
scan_volume 1
PYR_SAND=$PYR_TOTAL
echo "after: sandstone=$PYR_SAND (start template 1_21_9/desert_pyramid carries 6491; threshold >= 4000)"
[ "$PYR_SAND" -ge 4000 ] || fail "mss:desert_pyramid placed but only $PYR_SAND sandstone blocks are in the volume (threshold >= 4000 of the template's 6491)"
echo "chests in the placed volume: $CHESTS"
# first single chest (type=single), lowest y then x then z: deterministic
CHEST_POS=$(echo "$CHESTS" | tr ';' '\n' | grep 'type=single' | sort -t' ' -k2,2n -k1,1n | head -1 | awk '{print $1, $2, $3}')
[ -n "$CHEST_POS" ] || fail "the placed desert_pyramid volume holds no single chest"
read -r CX CY CZ <<<"$CHEST_POS"
CHEST_BLOCK=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block')
echo "chest at $CX $CY $CZ reads $CHEST_BLOCK"
[ "$CHEST_BLOCK" = "minecraft:chest" ] || fail "the single chest at $CX $CY $CZ reads $CHEST_BLOCK, not minecraft:chest"
# stand cell: first air neighbour in a fixed order; solid stone floor below it
SPOT=""
for d in "1 0" "-1 0" "0 1" "0 -1" "2 0" "-2 0" "0 2" "0 -2"; do
    set -- $d
    nb=$(ctl block $((CX + $1)) "$CY" $((CZ + $2)) | jq -r '.block // ""')
    if [ "$nb" = "minecraft:air" ]; then SPOT="$((CX + $1)) $((CZ + $2))"; break; fi
done
[ -n "$SPOT" ] || fail "no air stand cell next to the chest at $CX $CY $CZ"
read -r SX SZ <<<"$SPOT"
echo "floor: $(ctl command "setblock $SX $((CY - 1)) $SZ minecraft:stone" | jq -r '.chat | join("\n")')"
echo "tp: $(ctl command "tp @s $SX $CY $SZ" | jq -r '.chat | join("\n")')"
ctl wait 5 >/dev/null
PPOS=$(ctl state | jq -c '.player.position')
echo "player after tp: $PPOS"
echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
echo "interact: $INTERACT"
echo "$INTERACT" | grep -q '"screen":"container"' \
    || fail "interact with the pyramid chest at $CX $CY $CZ did not open a container: $INTERACT"
ctl wait 10 >/dev/null
CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
STACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
IDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
echo "container $CX $CY $CZ -> $STACKS stack(s); ids: $IDS"
[ "$STACKS" -ge 3 ] || fail "the pyramid chest rolled only $STACKS stack(s) (mss:rare rolls uniform 3..7, no empty entry)"
UNION="minecraft:diamond minecraft:iron_ingot minecraft:gold_ingot minecraft:emerald minecraft:golden_apple minecraft:enchanted_golden_apple minecraft:netherite_scrap minecraft:totem_of_undying minecraft:heart_of_the_sea minecraft:saddle minecraft:iron_horse_armor minecraft:golden_horse_armor minecraft:diamond_horse_armor minecraft:trident minecraft:diamond_sword minecraft:diamond_boots minecraft:diamond_chestplate minecraft:diamond_leggings minecraft:diamond_helmet minecraft:diamond_pickaxe minecraft:iron_sword minecraft:iron_chestplate minecraft:iron_helmet minecraft:iron_leggings minecraft:iron_boots minecraft:iron_pickaxe minecraft:book minecraft:enchanted_book minecraft:iron_nugget minecraft:gold_nugget minecraft:bread minecraft:apple minecraft:coal minecraft:torch minecraft:string minecraft:arrow"
for id in $IDS; do
    case " $UNION " in
        *" $id "*) ;;
        *) fail "the pyramid chest rolled $id, which is in neither mss:rare nor mss:general" ;;
    esac
done
ctl close >/dev/null 2>&1 || true
echo "the chest at $CX $CY $CZ rolled $STACKS stack(s) wholly in the carried union (ids: $IDS)"
PYR_CX=$CX; PYR_CY=$CY; PYR_CZ=$CZ

# ------------------------------------------------- leg E2: general double chest
say "E2. the pyramid top piece's mss:general double chest loot"
DC_POS=$(echo "$CHESTS" | tr ';' '\n' | grep -E 'type=(left|right)' | sort -t' ' -k2,2n -k1,1n | head -1 | awk '{print $1, $2, $3}')
[ -n "$DC_POS" ] || fail "the placed desert_pyramid volume holds no double chest (type=left/right)"
read -r DX DY DZ <<<"$DC_POS"
DC_BLOCK=$(ctl block "$DX" "$DY" "$DZ" | jq -r '.block')
echo "double chest half at $DX $DY $DZ reads $DC_BLOCK"
[ "$DC_BLOCK" = "minecraft:chest" ] || fail "the double chest at $DX $DY $DZ reads $DC_BLOCK, not minecraft:chest"
DSPOT=""
for d in "1 0" "-1 0" "0 1" "0 -1" "2 0" "-2 0" "0 2" "0 -2"; do
    set -- $d
    nb=$(ctl block $((DX + $1)) "$DY" $((DZ + $2)) | jq -r '.block // ""')
    if [ "$nb" = "minecraft:air" ]; then DSPOT="$((DX + $1)) $((DZ + $2))"; break; fi
done
[ -n "$DSPOT" ] || fail "no air stand cell next to the double chest at $DX $DY $DZ"
read -r DSX DSZ <<<"$DSPOT"
echo "floor: $(ctl command "setblock $DSX $((DY - 1)) $DSZ minecraft:stone" | jq -r '.chat | join("\n")')"
echo "tp: $(ctl command "tp @s $DSX $DY $DSZ" | jq -r '.chat | join("\n")')"
ctl wait 5 >/dev/null
echo "player after tp: $(ctl state | jq -c '.player.position')"
echo "look-at-block: $(ctl look-at-block "$DX" "$DY" "$DZ")"
INTERACT=$(ctl interact "$DX" "$DY" "$DZ")
echo "interact: $INTERACT"
echo "$INTERACT" | grep -q '"screen":"container"' \
    || fail "interact with the general double chest at $DX $DY $DZ did not open a container: $INTERACT"
ctl wait 10 >/dev/null
CONTAINER=$(ctl container "$DX" "$DY" "$DZ")
DSTACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
DIDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
DDETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
echo "container $DX $DY $DZ -> $DSTACKS stack(s); ids: $DIDS; detail: $DDETAIL"
[ "$DSTACKS" -ge 3 ] || fail "the mss:general double chest rolled only $DSTACKS stack(s) (pools roll 1..3 + 2..4 per half)"
GENERAL_UNION="minecraft:iron_ingot minecraft:iron_nugget minecraft:emerald minecraft:gold_nugget minecraft:bread minecraft:apple minecraft:coal minecraft:torch minecraft:string minecraft:arrow minecraft:gold_ingot minecraft:book minecraft:enchanted_book minecraft:golden_apple minecraft:diamond"
for id in $DIDS; do
    case " $GENERAL_UNION " in
        *" $id "*) ;;
        *) fail "the mss:general double chest rolled $id, which is in neither pool of the carried mss:general table" ;;
    esac
done
ctl close >/dev/null 2>&1 || true
echo "the mss:general double chest at $DX $DY $DZ rolled $DSTACKS stack(s) wholly in the mss:general union (ids: $DIDS)"

# ---------------------------------------------------------------- leg F: volcano
say "F. volcano: black_concrete in the +-96 sampled-height volume"
ctl command "forceload remove all" >/dev/null
ctl command "forceload add -128 1872 128 2096" >/dev/null
ctl tp 0 100 2000 >/dev/null
ctl wait 40 >/dev/null
BEFORE_VOLC=$(wide_count black_concrete 0 2000 96)
echo "before: black_concrete in the volcano volume=$BEFORE_VOLC (volume x[-96,95] z[1904,2095] y[32,319])"
[ "$BEFORE_VOLC" = 0 ] || fail "black_concrete was already in the volcano volume before the place ($BEFORE_VOLC)"
place volcano 0 2000
echo "$REPLY" | grep -q 'Generated structure "mss:volcano" at 0, 100, 2000' \
    || fail "the engine did not place mss:volcano at the anchor: $REPLY"
ctl wait 80 >/dev/null
VOLC=$(wide_count black_concrete 0 2000 96)
echo "after: black_concrete=$VOLC (start template 1_21_0/volcano carries 2422; threshold >= 2000)"
[ "$VOLC" -ge 2000 ] || fail "mss:volcano placed but only $VOLC black_concrete blocks are in the volume (threshold >= 2000 of the start template's 2422)"

# ------------------------------------------------- leg F2: volcano crystal chests
say "F2. the volcano's mss:crystal chests: interact until a crystal-only id rolls"
VOLC_CHESTS=""
for bx in -96 -64 -32 0 32 64; do
    for bz in 1904 1936 1968 2000 2032 2064; do
        for y1 in 32 64 96 128 160 192 224 256 288; do
            resp=$(ctl blocks "$bx" "$y1" "$bz" $((bx + 31)) $((y1 + 31)) $((bz + 31)))
            found=$(echo "$resp" | jq -r '.blocks[]? | select(.[3] | startswith("minecraft:chest")) | "\(.[0]) \(.[1]) \(.[2]) \(.[3])"' | tr '\n' ';')
            if [ -n "$found" ]; then VOLC_CHESTS="$VOLC_CHESTS$found"; fi
        done
    done
done
echo "chests in the volcano volume: $VOLC_CHESTS"
CRYSTAL_UNION="minecraft:iron_ingot minecraft:gold_ingot minecraft:emerald minecraft:diamond minecraft:amethyst_shard minecraft:amethyst_block minecraft:tinted_glass minecraft:experience_bottle minecraft:spyglass minecraft:iron_nugget minecraft:gold_nugget minecraft:lapis_lazuli minecraft:echo_shard"
CRYSTAL_ONLY="minecraft:amethyst_shard minecraft:amethyst_block minecraft:tinted_glass minecraft:experience_bottle minecraft:spyglass minecraft:lapis_lazuli minecraft:echo_shard"
CC_POS=""
CC_STACKS=0
CC_IDS=""
CC_DETAIL=""
VOLC_SORTED=$(echo "$VOLC_CHESTS" | tr ';' '\n' | grep 'type=single' | sort -t' ' -k2,2n -k1,1n -k3,3n)
while read -r CX CY CZ rest; do
    [ -n "${CX:-}" ] || continue
    [ -n "$CC_POS" ] && break
    echo "trying volcano chest at $CX $CY $CZ"
    CSPOT=""
    for d in "1 0" "-1 0" "0 1" "0 -1" "1 1" "1 -1" "-1 1" "-1 -1" "2 0" "-2 0" "0 2" "0 -2"; do
        set -- $d
        nb=$(ctl block $((CX + $1)) "$CY" $((CZ + $2)) | jq -r '.block // ""')
        if [ "$nb" = "minecraft:air" ]; then CSPOT="$((CX + $1)) $((CZ + $2))"; break; fi
    done
    if [ -z "$CSPOT" ]; then echo "no air stand cell next to the chest at $CX $CY $CZ; skipping"; continue; fi
    read -r CSX CSZ <<<"$CSPOT"
    echo "floor: $(ctl command "setblock $CSX $((CY - 1)) $CSZ minecraft:stone" | jq -r '.chat | join("\n")')"
    echo "tp: $(ctl command "tp @s $CSX $CY $CSZ" | jq -r '.chat | join("\n")')"
    ctl wait 5 >/dev/null
    echo "player after tp: $(ctl state | jq -c '.player.position')"
    echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
    INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
    echo "interact: $INTERACT"
    if ! echo "$INTERACT" | grep -q '"screen":"container"'; then
        echo "interact with $CX $CY $CZ did not open a container; skipping"
        continue
    fi
    ctl wait 10 >/dev/null
    CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
    CSTACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
    CIDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
    CDETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
    echo "container $CX $CY $CZ -> $CSTACKS stack(s); ids: $CIDS; detail: $CDETAIL"
    ctl close >/dev/null 2>&1 || true
    distinctive=""
    for id in $CIDS; do
        case " $CRYSTAL_ONLY " in *" $id "*) distinctive=1 ;; esac
    done
    if [ -z "$distinctive" ]; then
        echo "the chest at $CX $CY $CZ rolled no crystal-only id (a rare chest, or an overlapping crystal roll); continuing"
        continue
    fi
    [ "$CSTACKS" -ge 4 ] || fail "the crystal chest at $CX $CY $CZ rolled only $CSTACKS stack(s) (mss:crystal rolls 3..5 + 1..2, so >= 4)"
    for id in $CIDS; do
        case " $CRYSTAL_UNION " in
            *" $id "*) ;;
            *) fail "the crystal chest at $CX $CY $CZ rolled $id, which is not in the carried mss:crystal table" ;;
        esac
    done
    CC_POS="$CX $CY $CZ"
    CC_STACKS=$CSTACKS
    CC_IDS=$CIDS
    CC_DETAIL=$CDETAIL
done <<<"$VOLC_SORTED"
[ -n "$CC_POS" ] || fail "no chest in the volcano volume rolled a crystal-only id, so no mss:crystal chest was identified"
read -r CCX CCY CCZ <<<"$CC_POS"
echo "the mss:crystal chest at $CCX $CCY $CCZ rolled $CC_STACKS stack(s) wholly in the mss:crystal union (ids: $CC_IDS; detail: $CC_DETAIL)"

# ------------------------------------------------- leg F3: volcano rare chests
say "F3. the volcano's mss:rare chests: interact-order discrimination as F2"
RARE_GENERAL_UNION="minecraft:diamond minecraft:iron_ingot minecraft:gold_ingot minecraft:emerald minecraft:golden_apple minecraft:enchanted_golden_apple minecraft:netherite_scrap minecraft:totem_of_undying minecraft:heart_of_the_sea minecraft:saddle minecraft:iron_horse_armor minecraft:golden_horse_armor minecraft:diamond_horse_armor minecraft:trident minecraft:diamond_sword minecraft:diamond_boots minecraft:diamond_chestplate minecraft:diamond_leggings minecraft:diamond_helmet minecraft:diamond_pickaxe minecraft:iron_sword minecraft:iron_chestplate minecraft:iron_helmet minecraft:iron_leggings minecraft:iron_boots minecraft:iron_pickaxe minecraft:book minecraft:enchanted_book minecraft:iron_nugget minecraft:gold_nugget minecraft:bread minecraft:apple minecraft:coal minecraft:torch minecraft:string minecraft:arrow"
RARE_ONLY="minecraft:golden_apple minecraft:enchanted_golden_apple minecraft:netherite_scrap minecraft:totem_of_undying minecraft:heart_of_the_sea minecraft:saddle minecraft:iron_horse_armor minecraft:golden_horse_armor minecraft:diamond_horse_armor minecraft:trident minecraft:diamond_sword minecraft:diamond_boots minecraft:diamond_chestplate minecraft:diamond_leggings minecraft:diamond_helmet minecraft:diamond_pickaxe minecraft:iron_sword minecraft:iron_chestplate minecraft:iron_helmet minecraft:iron_leggings minecraft:iron_boots minecraft:iron_pickaxe minecraft:book minecraft:enchanted_book minecraft:bread minecraft:apple minecraft:coal minecraft:torch minecraft:string minecraft:arrow"
RC_POS=""
RC_STACKS=0
RC_IDS=""
RC_DETAIL=""
while read -r CX CY CZ rest; do
    [ -n "${CX:-}" ] || continue
    [ -n "$RC_POS" ] && break
    echo "trying volcano chest at $CX $CY $CZ for a rare-only roll"
    CSPOT=""
    for d in "1 0" "-1 0" "0 1" "0 -1" "1 1" "1 -1" "-1 1" "-1 -1" "2 0" "-2 0" "0 2" "0 -2"; do
        set -- $d
        nb=$(ctl block $((CX + $1)) "$CY" $((CZ + $2)) | jq -r '.block // ""')
        if [ "$nb" = "minecraft:air" ]; then CSPOT="$((CX + $1)) $((CZ + $2))"; break; fi
    done
    if [ -z "$CSPOT" ]; then echo "no air stand cell next to the chest at $CX $CY $CZ; skipping"; continue; fi
    read -r CSX CSZ <<<"$CSPOT"
    echo "floor: $(ctl command "setblock $CSX $((CY - 1)) $CSZ minecraft:stone" | jq -r '.chat | join("\n")')"
    echo "tp: $(ctl command "tp @s $CSX $CY $CSZ" | jq -r '.chat | join("\n")')"
    ctl wait 5 >/dev/null
    echo "player after tp: $(ctl state | jq -c '.player.position')"
    echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
    INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
    echo "interact: $INTERACT"
    if ! echo "$INTERACT" | grep -q '"screen":"container"'; then
        echo "interact with $CX $CY $CZ did not open a container; skipping"
        continue
    fi
    ctl wait 10 >/dev/null
    CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
    CSTACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
    CIDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
    CDETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
    echo "container $CX $CY $CZ -> $CSTACKS stack(s); ids: $CIDS; detail: $CDETAIL"
    ctl close >/dev/null 2>&1 || true
    distinctive=""
    for id in $CIDS; do
        case " $RARE_ONLY " in *" $id "*) distinctive=1 ;; esac
    done
    if [ -z "$distinctive" ]; then
        echo "the chest at $CX $CY $CZ rolled no rare-only id (a crystal chest, or an overlapping rare roll); continuing"
        continue
    fi
    [ "$CSTACKS" -ge 3 ] || fail "the rare chest at $CX $CY $CZ rolled only $CSTACKS stack(s) (mss:rare rolls uniform 3..7, so >= 3)"
    for id in $CIDS; do
        case " $RARE_GENERAL_UNION " in
            *" $id "*) ;;
            *) fail "the rare chest at $CX $CY $CZ rolled $id, which is in neither mss:rare nor mss:general" ;;
        esac
    done
    RC_POS="$CX $CY $CZ"
    RC_STACKS=$CSTACKS
    RC_IDS=$CIDS
    RC_DETAIL=$CDETAIL
done <<<"$VOLC_SORTED"
[ -n "$RC_POS" ] || fail "no chest in the volcano volume rolled a rare-only id, so no mss:rare chest was identified"
read -r RCX RCY RCZ <<<"$RC_POS"
echo "the mss:rare chest at $RCX $RCY $RCZ rolled $RC_STACKS stack(s) wholly in the rare+general union (ids: $RC_IDS; detail: $RC_DETAIL)"

# ------------------------------------------------------- leg G: small_oak_house
say "G. small_oak_house: cobblestone_stairs at the anchor"
site 0 2400
BEFORE_STAIRS=$(box_count cobblestone_stairs 0 2400)
echo "before: cobblestone_stairs=$BEFORE_STAIRS"
[ "$BEFORE_STAIRS" = 0 ] || fail "cobblestone_stairs was already in the small_oak_house box before the place"
place small_oak_house 0 2400
echo "$REPLY" | grep -q 'Generated structure "mss:small_oak_house" at 0, 100, 2400' \
    || fail "the engine did not place mss:small_oak_house at the anchor: $REPLY"
STAIRS=$(box_count cobblestone_stairs 0 2400)
echo "after: cobblestone_stairs=$STAIRS (start template 1_21_4/small_oak_house carries 92)"
[ "$STAIRS" -ge 50 ] || fail "mss:small_oak_house placed but only $STAIRS cobblestone_stairs blocks are in range (threshold >= 50 of the template's 92)"

# ------------------------------------------- leg G2: small_oak houses_uncommon
say "G2. the small_oak_house mss:houses_uncommon chest loot"
HOUSE_CHESTS=""
for bx in -32 0; do
    for bz in 2368 2400; do
        for y1 in 32 64 96 128 160 192 224 256 288; do
            resp=$(ctl blocks "$bx" "$y1" "$bz" $((bx + 31)) $((y1 + 31)) $((bz + 31)))
            found=$(echo "$resp" | jq -r '.blocks[]? | select(.[3] | startswith("minecraft:chest")) | "\(.[0]) \(.[1]) \(.[2]) \(.[3])"' | tr '\n' ';')
            if [ -n "$found" ]; then HOUSE_CHESTS="$HOUSE_CHESTS$found"; fi
        done
    done
done
echo "chests in the small_oak_house box: $HOUSE_CHESTS"
HU_UNION="minecraft:charcoal minecraft:coal minecraft:iron_ingot minecraft:gold_nugget minecraft:bread minecraft:cooked_chicken minecraft:flint_and_steel minecraft:emerald minecraft:clock minecraft:compass minecraft:leather_chestplate minecraft:golden_apple minecraft:book minecraft:enchanted_book minecraft:potion minecraft:iron_sword minecraft:ender_pearl minecraft:diamond"
HU_POS=""
HU_STACKS=0
HU_IDS=""
HU_DETAIL=""
EMPTY_OK=0
HOUSE_SORTED=$(echo "$HOUSE_CHESTS" | tr ';' '\n' | grep 'type=single' | sort -t' ' -k2,2n -k1,1n -k3,3n)
while read -r CX CY CZ rest; do
    [ -n "${CX:-}" ] || continue
    echo "trying small_oak_house chest at $CX $CY $CZ"
    HSPOT=""
    for d in "1 0" "-1 0" "0 1" "0 -1" "1 1" "1 -1" "-1 1" "-1 -1" "2 0" "-2 0" "0 2" "0 -2"; do
        set -- $d
        nb=$(ctl block $((CX + $1)) "$CY" $((CZ + $2)) | jq -r '.block // ""')
        if [ "$nb" = "minecraft:air" ]; then HSPOT="$((CX + $1)) $((CZ + $2))"; break; fi
    done
    [ -n "$HSPOT" ] || fail "no air stand cell next to the small_oak_house chest at $CX $CY $CZ"
    read -r HSX HSZ <<<"$HSPOT"
    echo "floor: $(ctl command "setblock $HSX $((CY - 1)) $HSZ minecraft:stone" | jq -r '.chat | join("\n")')"
    echo "tp: $(ctl command "tp @s $HSX $CY $HSZ" | jq -r '.chat | join("\n")')"
    ctl wait 5 >/dev/null
    echo "player after tp: $(ctl state | jq -c '.player.position')"
    echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
    INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
    echo "interact: $INTERACT"
    echo "$INTERACT" | grep -q '"screen":"container"' \
        || fail "interact with the small_oak_house chest at $CX $CY $CZ did not open a container: $INTERACT"
    ctl wait 10 >/dev/null
    CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
    HSTACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
    HIDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
    HDETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
    echo "container $CX $CY $CZ -> $HSTACKS stack(s); ids: $HIDS; detail: $HDETAIL"
    ctl close >/dev/null 2>&1 || true
    in_hu=1
    in_empty=1
    for id in $HIDS; do
        case " $HU_UNION " in *" $id "*) ;; *) in_hu=0 ;; esac
        case " minecraft:cobweb minecraft:string " in *" $id "*) ;; *) in_empty=0 ;; esac
    done
    if [ "$in_hu" = 1 ] && [ "$HSTACKS" -ge 2 ]; then
        HU_POS="$CX $CY $CZ"
        HU_STACKS=$HSTACKS
        HU_IDS=$HIDS
        HU_DETAIL=$HDETAIL
    elif [ "$in_empty" = 1 ]; then
        EMPTY_OK=1
        echo "the chest at $CX $CY $CZ is the template's other chest: $HSTACKS stack(s) wholly in the carried mss:empty union {cobweb, string}"
    else
        fail "the small_oak_house chest at $CX $CY $CZ rolled $HSTACKS stack(s) ($HIDS), in neither the mss:houses_uncommon nor the mss:empty carried union"
    fi
done <<<"$HOUSE_SORTED"
[ -n "$HU_POS" ] || fail "no chest in the small_oak_house box rolled >= 2 stacks wholly in the mss:houses_uncommon union"
[ "$EMPTY_OK" = 1 ] || fail "the small_oak_house template's second chest (mss:empty) was not identified by its roll"
read -r HUX HUY HUZ <<<"$HU_POS"
echo "the mss:houses_uncommon chest at $HUX $HUY $HUZ rolled $HU_STACKS stack(s) wholly in the mss:houses_uncommon union (ids: $HU_IDS; detail: $HU_DETAIL)"

# ---------------------------------------------------------------- leg H: tree_2
say "H. tree_2: oak_wood at the anchor"
site 0 3200
BEFORE_T2=$(box_count oak_wood 0 3200)
echo "before: oak_wood=$BEFORE_T2"
[ "$BEFORE_T2" = 0 ] || fail "oak_wood was already in the tree_2 box before the place"
place tree_2 0 3200
echo "$REPLY" | grep -q 'Generated structure "mss:tree_2" at 0, 100, 3200' \
    || fail "the engine did not place mss:tree_2 at the anchor: $REPLY"
T2=$(box_count oak_wood 0 3200)
echo "after: oak_wood=$T2 (start template 1_21_0/tree_2 carries 40)"
[ "$T2" -ge 20 ] || fail "mss:tree_2 placed but only $T2 oak_wood blocks are in range (threshold >= 20 of the template's 40)"

# ---------------------------------------------- leg I: small_deepslate_house
say "I. small_deepslate_house: deepslate_tiles at the anchor"
site 0 3600
BEFORE_DEEP=$(box_count deepslate_tiles 0 3600)
echo "before: deepslate_tiles=$BEFORE_DEEP"
[ "$BEFORE_DEEP" = 0 ] || fail "deepslate_tiles was already in the small_deepslate_house box before the place"
place small_deepslate_house 0 3600
echo "$REPLY" | grep -q 'Generated structure "mss:small_deepslate_house" at 0, 100, 3600' \
    || fail "the engine did not place mss:small_deepslate_house at the anchor: $REPLY"
DEEP=$(box_count deepslate_tiles 0 3600)
echo "after: deepslate_tiles=$DEEP (start template 1_21_4/small_deepslate_house carries 71)"
[ "$DEEP" -ge 35 ] || fail "mss:small_deepslate_house placed but only $DEEP deepslate_tiles blocks are in range (threshold >= 35 of the template's 71)"

# ------------------------------------------- leg I2: deepslate double chest
say "I2. the small_deepslate_house mss:houses_uncommon double chest loot"
DEEP_CHESTS=""
for bx in -32 0; do
    for bz in 3568 3600; do
        for y1 in 32 64 96 128 160 192 224 256 288; do
            resp=$(ctl blocks "$bx" "$y1" "$bz" $((bx + 31)) $((y1 + 31)) $((bz + 31)))
            found=$(echo "$resp" | jq -r '.blocks[]? | select(.[3] | startswith("minecraft:chest")) | "\(.[0]) \(.[1]) \(.[2]) \(.[3])"' | tr '\n' ';')
            if [ -n "$found" ]; then DEEP_CHESTS="$DEEP_CHESTS$found"; fi
        done
    done
done
echo "chests in the small_deepslate_house box: $DEEP_CHESTS"
DC2_SORTED=$(echo "$DEEP_CHESTS" | tr ';' '\n' | grep -E 'type=(left|right)' | sort -t' ' -k2,2n -k1,1n -k3,3n)
[ -n "$DC2_SORTED" ] || fail "the placed small_deepslate_house box holds no double chest (type=left/right)"
HU2_UNION="minecraft:charcoal minecraft:coal minecraft:iron_ingot minecraft:gold_nugget minecraft:bread minecraft:cooked_chicken minecraft:flint_and_steel minecraft:emerald minecraft:clock minecraft:compass minecraft:leather_chestplate minecraft:golden_apple minecraft:book minecraft:enchanted_book minecraft:potion minecraft:iron_sword minecraft:ender_pearl minecraft:diamond"
DC2_HALVES=0
DC2_STACKS=0
DC2_IDS=""
DC2_DETAIL=""
while read -r CX CY CZ rest; do
    [ -n "${CX:-}" ] || continue
    echo "trying small_deepslate_house double-chest half at $CX $CY $CZ ($rest)"
    # legs5 probes: neither half has an air neighbour at chest height; the
    # front cell (facing=north, z-1) holds moss_carpet on a solid floor.
    # Standing in that carpet cell as-is opens the container (probe2 A);
    # clearing it to air also works (probe2 B). Try the front/passable
    # cells first, then any air neighbour.
    DSPOT=""; DSPOT_BLOCK=""
    for d in "0 -1" "1 0" "-1 0" "0 1" "0 -2" "1 1" "1 -1" "-1 1" "-1 -1" "2 0" "-2 0" "0 2"; do
        set -- $d
        nb=$(ctl block $((CX + $1)) "$CY" $((CZ + $2)) | jq -r '.block // ""')
        case "$nb" in
            minecraft:air|minecraft:moss_carpet|minecraft:short_grass|minecraft:tall_grass)
                DSPOT="$((CX + $1)) $((CZ + $2))"; DSPOT_BLOCK="$nb"; break ;;
        esac
    done
    [ -n "$DSPOT" ] || fail "no passable stand cell next to the small_deepslate_house double chest at $CX $CY $CZ"
    read -r DSX2 DSZ2 <<<"$DSPOT"
    BELOW=$(ctl block "$DSX2" $((CY - 1)) "$DSZ2" | jq -r '.block // ""')
    echo "stand cell $DSX2 $CY $DSZ2 is $DSPOT_BLOCK below=$BELOW"
    if [ "$DSPOT_BLOCK" = "minecraft:air" ] || [ "$BELOW" = "minecraft:air" ]; then
        echo "floor: $(ctl command "setblock $DSX2 $((CY - 1)) $DSZ2 minecraft:stone" | jq -r '.chat | join("\n")')"
    fi
    echo "tp: $(ctl command "tp @s $DSX2 $CY $DSZ2" | jq -r '.chat | join("\n")')"
    ctl wait 5 >/dev/null
    echo "player after tp: $(ctl state | jq -c '.player.position')"
    echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
    INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
    echo "interact: $INTERACT"
    if ! echo "$INTERACT" | grep -q '"screen":"container"' && [ "$DSPOT_BLOCK" != "minecraft:air" ]; then
        # probe2 B route: clear the passable stand cell to air and retry.
        echo "clear stand cell: $(ctl command "setblock $DSX2 $CY $DSZ2 minecraft:air" | jq -r '.chat | join("\n")')"
        echo "tp: $(ctl command "tp @s $DSX2 $CY $DSZ2" | jq -r '.chat | join("\n")')"
        ctl wait 5 >/dev/null
        echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
        INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
        echo "interact: $INTERACT"
    fi
    echo "$INTERACT" | grep -q '"screen":"container"' \
        || fail "interact with the small_deepslate_house double chest at $CX $CY $CZ did not open a container: $INTERACT"
    ctl wait 10 >/dev/null
    CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
    HSTACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
    HIDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
    HDETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
    echo "container $CX $CY $CZ -> $HSTACKS stack(s); ids: $HIDS; detail: $HDETAIL"
    ctl close >/dev/null 2>&1 || true
    [ "$HSTACKS" -ge 2 ] || fail "the small_deepslate_house double-chest half at $CX $CY $CZ rolled only $HSTACKS stack(s) (mss:houses_uncommon rolls 2..5 + 0..1 per half, so >= 2)"
    for id in $HIDS; do
        case " $HU2_UNION " in
            *" $id "*) ;;
            *) fail "the small_deepslate_house houses_uncommon double chest at $CX $CY $CZ rolled $id, which is not in the carried mss:houses_uncommon union" ;;
        esac
    done
    DC2_HALVES=$((DC2_HALVES + 1))
    if [ "$DC2_HALVES" = 1 ]; then
        DC2_STACKS=$HSTACKS
        DC2_IDS=$HIDS
        DC2_DETAIL=$HDETAIL
        DC2_POS="$CX $CY $CZ"
    fi
done <<<"$DC2_SORTED"
[ "$DC2_HALVES" -ge 1 ] || fail "no small_deepslate_house double-chest half was interacted"
read -r D2X D2Y D2Z <<<"$DC2_POS"
echo "the small_deepslate_house houses_uncommon double chest (first half at $D2X $D2Y $D2Z, $DC2_HALVES half/halves interacted) rolled $DC2_STACKS stack(s) wholly in the mss:houses_uncommon union (ids: $DC2_IDS; detail: $DC2_DETAIL)"

# ---------------------------------------------------------------- leg J: tree_3
say "J. tree_3: oak_wood at the anchor"
site 0 4000
BEFORE_T3=$(box_count oak_wood 0 4000)
echo "before: oak_wood=$BEFORE_T3"
[ "$BEFORE_T3" = 0 ] || fail "oak_wood was already in the tree_3 box before the place"
place tree_3 0 4000
echo "$REPLY" | grep -q 'Generated structure "mss:tree_3" at 0, 100, 4000' \
    || fail "the engine did not place mss:tree_3 at the anchor: $REPLY"
T3=$(box_count oak_wood 0 4000)
echo "after: oak_wood=$T3 (start template 1_21_0/tree_3 carries 40)"
[ "$T3" -ge 20 ] || fail "mss:tree_3 placed but only $T3 oak_wood blocks are in range (threshold >= 20 of the template's 40)"

# ------------------------------------------------------- leg K: calcite_house
say "K. calcite_house: calcite at the anchor"
site 0 4400
BEFORE_CAL=$(box_count calcite 0 4400)
echo "before: calcite=$BEFORE_CAL"
[ "$BEFORE_CAL" = 0 ] || fail "calcite was already in the calcite_house box before the place"
place calcite_house 0 4400
echo "$REPLY" | grep -q 'Generated structure "mss:calcite_house" at 0, 100, 4400' \
    || fail "the engine did not place mss:calcite_house at the anchor: $REPLY"
CAL=$(box_count calcite 0 4400)
echo "after: calcite=$CAL (start template 1_21_0/calcite_house carries 113)"
[ "$CAL" -ge 56 ] || fail "mss:calcite_house placed but only $CAL calcite blocks are in range (threshold >= 56 of the template's 113)"

# ------------------------------------------- leg K2: calcite houses_rare
say "K2. the calcite_house mss:houses_rare chest loot"
CAL_CHESTS=""
for bx in -32 0; do
    for bz in 4368 4400; do
        for y1 in 32 64 96 128 160 192 224 256 288; do
            resp=$(ctl blocks "$bx" "$y1" "$bz" $((bx + 31)) $((y1 + 31)) $((bz + 31)))
            found=$(echo "$resp" | jq -r '.blocks[]? | select(.[3] | startswith("minecraft:chest")) | "\(.[0]) \(.[1]) \(.[2]) \(.[3])"' | tr '\n' ';')
            if [ -n "$found" ]; then CAL_CHESTS="$CAL_CHESTS$found"; fi
        done
    done
done
echo "chests in the calcite_house box: $CAL_CHESTS"
HR_UNION="minecraft:candle minecraft:lantern minecraft:clock minecraft:compass minecraft:name_tag minecraft:gold_nugget minecraft:string minecraft:iron_ingot minecraft:gold_ingot minecraft:diamond minecraft:lapis_lazuli minecraft:redstone minecraft:redstone_block minecraft:book minecraft:enchanted_book minecraft:golden_apple minecraft:experience_bottle minecraft:diamond_sword minecraft:saddle minecraft:enchanted_golden_apple"
HR_POS=""
HR_STACKS=0
HR_IDS=""
HR_DETAIL=""
CAL_SORTED=$(echo "$CAL_CHESTS" | tr ';' '\n' | grep 'type=single' | sort -t' ' -k2,2n -k1,1n -k3,3n)
while read -r CX CY CZ rest; do
    [ -n "${CX:-}" ] || continue
    [ -n "$HR_POS" ] && break
    echo "trying calcite_house chest at $CX $CY $CZ"
    HSPOT=""; HSPOT_BLOCK=""
    for d in "1 0" "-1 0" "0 1" "0 -1" "1 1" "1 -1" "-1 1" "-1 -1" "2 0" "-2 0" "0 2" "0 -2"; do
        set -- $d
        nb=$(ctl block $((CX + $1)) "$CY" $((CZ + $2)) | jq -r '.block // ""')
        case "$nb" in
            minecraft:air|minecraft:moss_carpet|minecraft:short_grass|minecraft:tall_grass|minecraft:snow)
                HSPOT="$((CX + $1)) $((CZ + $2))"; HSPOT_BLOCK="$nb"; break ;;
        esac
    done
    if [ -z "$HSPOT" ]; then echo "no passable stand cell next to the chest at $CX $CY $CZ; skipping"; continue; fi
    read -r HSX HSZ <<<"$HSPOT"
    BELOW=$(ctl block "$HSX" $((CY - 1)) "$HSZ" | jq -r '.block // ""')
    echo "stand cell $HSX $CY $HSZ is $HSPOT_BLOCK below=$BELOW"
    if [ "$HSPOT_BLOCK" = "minecraft:air" ] || [ "$BELOW" = "minecraft:air" ]; then
        echo "floor: $(ctl command "setblock $HSX $((CY - 1)) $HSZ minecraft:stone" | jq -r '.chat | join("\n")')"
    fi
    echo "tp: $(ctl command "tp @s $HSX $CY $HSZ" | jq -r '.chat | join("\n")')"
    ctl wait 5 >/dev/null
    echo "player after tp: $(ctl state | jq -c '.player.position')"
    echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
    INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
    echo "interact: $INTERACT"
    if ! echo "$INTERACT" | grep -q '"screen":"container"' && [ "$HSPOT_BLOCK" != "minecraft:air" ]; then
        # legs5 probe2 route: clear the passable stand cell to air and retry.
        echo "clear stand cell: $(ctl command "setblock $HSX $CY $HSZ minecraft:air" | jq -r '.chat | join("\n")')"
        echo "tp: $(ctl command "tp @s $HSX $CY $HSZ" | jq -r '.chat | join("\n")')"
        ctl wait 5 >/dev/null
        echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
        INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
        echo "interact: $INTERACT"
    fi
    if ! echo "$INTERACT" | grep -q '"screen":"container"'; then
        echo "interact with $CX $CY $CZ did not open a container; skipping"
        continue
    fi
    ctl wait 10 >/dev/null
    CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
    HSTACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
    HIDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
    HDETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
    echo "container $CX $CY $CZ -> $HSTACKS stack(s); ids: $HIDS; detail: $HDETAIL"
    ctl close >/dev/null 2>&1 || true
    in_hr=1
    for id in $HIDS; do
        case " $HR_UNION " in *" $id "*) ;; *) in_hr=0 ;; esac
    done
    if [ "$in_hr" = 1 ] && [ "$HSTACKS" -ge 6 ]; then
        HR_POS="$CX $CY $CZ"
        HR_STACKS=$HSTACKS
        HR_IDS=$HIDS
        HR_DETAIL=$HDETAIL
    else
        echo "the chest at $CX $CY $CZ rolled $HSTACKS stack(s) ($HIDS), not >= 6 stacks wholly in the carried mss:houses_rare union; continuing"
    fi
done <<<"$CAL_SORTED"
[ -n "$HR_POS" ] || fail "no chest in the calcite_house box rolled >= 6 stacks wholly in the carried mss:houses_rare union"
read -r HRX HRY HRZ <<<"$HR_POS"
echo "the mss:houses_rare chest at $HRX $HRY $HRZ rolled $HR_STACKS stack(s) wholly in the mss:houses_rare union (ids: $HR_IDS; detail: $HR_DETAIL)"

# ---------------------------------------------------------------- leg L: tree_4
say "L. tree_4: oak_wood at the anchor"
site 0 4800
BEFORE_T4=$(box_count oak_wood 0 4800)
echo "before: oak_wood=$BEFORE_T4"
[ "$BEFORE_T4" = 0 ] || fail "oak_wood was already in the tree_4 box before the place"
place tree_4 0 4800
echo "$REPLY" | grep -q 'Generated structure "mss:tree_4" at 0, 100, 4800' \
    || fail "the engine did not place mss:tree_4 at the anchor: $REPLY"
T4=$(box_count oak_wood 0 4800)
echo "after: oak_wood=$T4 (start template 1_21_0/tree_4 carries 90)"
[ "$T4" -ge 45 ] || fail "mss:tree_4 placed but only $T4 oak_wood blocks are in range (threshold >= 45 of the template's 90)"

# --------------------------------------------------------- leg M: diorite_house
say "M. diorite_house: stripped_spruce_wood in the +-96 sampled-height volume"
ctl command "forceload remove all" >/dev/null
ctl command "forceload add -128 5072 128 5328" >/dev/null
ctl tp 0 100 5200 >/dev/null
ctl wait 40 >/dev/null
BEFORE_DIOR=$(wide_count stripped_spruce_wood 0 5200 96)
echo "before: stripped_spruce_wood in the diorite_house volume=$BEFORE_DIOR (volume x[-96,95] z[5104,5295] y[32,319], 324 32^3 boxes)"
[ "$BEFORE_DIOR" = 0 ] || fail "stripped_spruce_wood was already in the diorite_house volume before the place ($BEFORE_DIOR)"
place diorite_house 0 5200
echo "$REPLY" | grep -q 'Generated structure "mss:diorite_house" at 0, 100, 5200' \
    || fail "the engine did not place mss:diorite_house at the anchor: $REPLY"
ctl wait 80 >/dev/null
DIOR=$(wide_count stripped_spruce_wood 0 5200 96)
echo "after: stripped_spruce_wood=$DIOR (start template 1_21_5/diorite_house carries 498; threshold >= 249)"
[ "$DIOR" -ge 249 ] || fail "mss:diorite_house placed but only $DIOR stripped_spruce_wood blocks are in the volume (threshold >= 249 of the start template's 498)"

# ------------------------------------------- leg M2: diorite HU chest
say "M2. the diorite_house mss:houses_uncommon chest loot"
DIOR_CHESTS=""
for bx in -96 -64 -32 0 32 64; do
    for bz in 5104 5136 5168 5200 5232 5264; do
        for y1 in 32 64 96 128 160 192 224 256 288; do
            resp=$(ctl blocks "$bx" "$y1" "$bz" $((bx + 31)) $((y1 + 31)) $((bz + 31)))
            found=$(echo "$resp" | jq -r '.blocks[]? | select(.[3] | startswith("minecraft:chest")) | "\(.[0]) \(.[1]) \(.[2]) \(.[3])"' | tr '\n' ';')
            if [ -n "$found" ]; then DIOR_CHESTS="$DIOR_CHESTS$found"; fi
        done
    done
done
echo "chests in the diorite_house volume: $DIOR_CHESTS"
DIOR_HU_UNION="minecraft:charcoal minecraft:coal minecraft:iron_ingot minecraft:gold_nugget minecraft:bread minecraft:cooked_chicken minecraft:flint_and_steel minecraft:emerald minecraft:clock minecraft:compass minecraft:leather_chestplate minecraft:golden_apple minecraft:book minecraft:enchanted_book minecraft:potion minecraft:iron_sword minecraft:ender_pearl minecraft:diamond"
DIOR_CRYSTAL_ONLY="minecraft:amethyst_shard minecraft:amethyst_block minecraft:tinted_glass minecraft:experience_bottle minecraft:spyglass minecraft:lapis_lazuli minecraft:echo_shard"
DIOR_HU_ONLY="minecraft:charcoal minecraft:coal minecraft:bread minecraft:cooked_chicken minecraft:flint_and_steel minecraft:clock minecraft:compass minecraft:leather_chestplate minecraft:golden_apple minecraft:book minecraft:enchanted_book minecraft:potion minecraft:iron_sword minecraft:ender_pearl"
DIOR_POS=""
DIOR_STACKS=0
DIOR_IDS=""
DIOR_DETAIL=""
DIOR_AMBIG_POS=""
DIOR_AMBIG_STACKS=0
DIOR_AMBIG_IDS=""
DIOR_AMBIG_DETAIL=""
DIOR_SORTED=$(echo "$DIOR_CHESTS" | tr ';' '\n' | grep 'type=single' | sort -t' ' -k2,2n -k1,1n -k3,3n)
while read -r CX CY CZ rest; do
    [ -n "${CX:-}" ] || continue
    [ -n "$DIOR_POS" ] && break
    echo "trying diorite_house chest at $CX $CY $CZ"
    DSPOT=""; DSPOT_BLOCK=""
    for d in "1 0" "-1 0" "0 1" "0 -1" "1 1" "1 -1" "-1 1" "-1 -1" "2 0" "-2 0" "0 2" "0 -2"; do
        set -- $d
        nb=$(ctl block $((CX + $1)) "$CY" $((CZ + $2)) | jq -r '.block // ""')
        case "$nb" in
            minecraft:air|minecraft:moss_carpet|minecraft:short_grass|minecraft:tall_grass|minecraft:snow)
                DSPOT="$((CX + $1)) $((CZ + $2))"; DSPOT_BLOCK="$nb"; break ;;
        esac
    done
    if [ -z "$DSPOT" ]; then echo "no passable stand cell next to the chest at $CX $CY $CZ; skipping"; continue; fi
    read -r DSX DSZ <<<"$DSPOT"
    BELOW=$(ctl block "$DSX" $((CY - 1)) "$DSZ" | jq -r '.block // ""')
    echo "stand cell $DSX $CY $DSZ is $DSPOT_BLOCK below=$BELOW"
    if [ "$DSPOT_BLOCK" = "minecraft:air" ] || [ "$BELOW" = "minecraft:air" ]; then
        echo "floor: $(ctl command "setblock $DSX $((CY - 1)) $DSZ minecraft:stone" | jq -r '.chat | join("\n")')"
    fi
    echo "tp: $(ctl command "tp @s $DSX $CY $DSZ" | jq -r '.chat | join("\n")')"
    ctl wait 5 >/dev/null
    echo "player after tp: $(ctl state | jq -c '.player.position')"
    echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
    INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
    echo "interact: $INTERACT"
    if ! echo "$INTERACT" | grep -q '"screen":"container"' && [ "$DSPOT_BLOCK" != "minecraft:air" ]; then
        echo "clear stand cell: $(ctl command "setblock $DSX $CY $DSZ minecraft:air" | jq -r '.chat | join("\n")')"
        echo "tp: $(ctl command "tp @s $DSX $CY $DSZ" | jq -r '.chat | join("\n")')"
        ctl wait 5 >/dev/null
        echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
        INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
        echo "interact: $INTERACT"
    fi
    if ! echo "$INTERACT" | grep -q '"screen":"container"'; then
        echo "interact with $CX $CY $CZ did not open a container; skipping"
        continue
    fi
    ctl wait 10 >/dev/null
    CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
    DSTACKS2=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
    DIDS2=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
    DDETAIL2=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
    echo "container $CX $CY $CZ -> $DSTACKS2 stack(s); ids: $DIDS2; detail: $DDETAIL2"
    ctl close >/dev/null 2>&1 || true
    crystal_only=0
    hu_only=0
    in_hu=1
    for id in $DIDS2; do
        case " $DIOR_CRYSTAL_ONLY " in *" $id "*) crystal_only=1 ;; esac
        case " $DIOR_HU_ONLY " in *" $id "*) hu_only=1 ;; esac
        case " $DIOR_HU_UNION " in *" $id "*) ;; *) in_hu=0 ;; esac
    done
    if [ "$crystal_only" = 1 ]; then
        echo "the chest at $CX $CY $CZ rolled a crystal-only id (a mss:crystal chest); continuing"
        continue
    fi
    if [ "$in_hu" = 1 ] && [ "$DSTACKS2" -ge 2 ] && [ "$hu_only" = 1 ]; then
        DIOR_POS="$CX $CY $CZ"
        DIOR_STACKS=$DSTACKS2
        DIOR_IDS=$DIDS2
        DIOR_DETAIL=$DDETAIL2
    elif [ "$in_hu" = 1 ] && [ "$DSTACKS2" -ge 2 ] && [ -z "$DIOR_AMBIG_POS" ]; then
        DIOR_AMBIG_POS="$CX $CY $CZ"
        DIOR_AMBIG_STACKS=$DSTACKS2
        DIOR_AMBIG_IDS=$DIDS2
        DIOR_AMBIG_DETAIL=$DDETAIL2
        echo "the chest at $CX $CY $CZ rolled $DSTACKS2 stack(s) wholly in the houses_uncommon union but with overlap-only ids (iron_ingot/gold_nugget/emerald/diamond): kept as an ambiguous fallback candidate"
    else
        echo "the chest at $CX $CY $CZ rolled $DSTACKS2 stack(s) ($DIDS2), neither a crystal-only roll nor >= 2 stacks wholly in the houses_uncommon union; continuing"
    fi
done <<<"$DIOR_SORTED"
if [ -z "$DIOR_POS" ] && [ -n "$DIOR_AMBIG_POS" ]; then
    # Fallback: the probe's deterministic site for this chest is
    # -5/217/5184; prefer the ambiguous candidate there, else the first.
    if [ "$DIOR_AMBIG_POS" = "-5 217 5184" ]; then
        echo "fallback: the ambiguous candidate is the probe-determined houses_uncommon chest site"
    else
        echo "fallback: no chest rolled a houses_uncommon-only id; using the first overlap-only candidate"
    fi
    DIOR_POS=$DIOR_AMBIG_POS
    DIOR_STACKS=$DIOR_AMBIG_STACKS
    DIOR_IDS=$DIOR_AMBIG_IDS
    DIOR_DETAIL=$DIOR_AMBIG_DETAIL
fi
[ -n "$DIOR_POS" ] || fail "no chest in the diorite_house volume rolled >= 2 stacks wholly in the mss:houses_uncommon union"
read -r DIORX DIORY DIORZ <<<"$DIOR_POS"
echo "the mss:houses_uncommon chest at $DIORX $DIORY $DIORZ rolled $DIOR_STACKS stack(s) wholly in the mss:houses_uncommon union (ids: $DIOR_IDS; detail: $DIOR_DETAIL)"

# ---------------------------------------------------------------- leg N: tree_5
say "N. tree_5: oak_wood at the anchor"
site 0 5600
BEFORE_T5=$(box_count oak_wood 0 5600)
echo "before: oak_wood=$BEFORE_T5"
[ "$BEFORE_T5" = 0 ] || fail "oak_wood was already in the tree_5 box before the place"
place tree_5 0 5600
echo "$REPLY" | grep -q 'Generated structure "mss:tree_5" at 0, 100, 5600' \
    || fail "the engine did not place mss:tree_5 at the anchor: $REPLY"
T5=$(box_count oak_wood 0 5600)
echo "after: oak_wood=$T5 (start template 1_21_0/tree_5 carries 26)"
[ "$T5" -ge 13 ] || fail "mss:tree_5 placed but only $T5 oak_wood blocks are in range (threshold >= 13 of the template's 26)"

# --------------------------------------------------------- leg O: white_house
say "O. white_house: bone_block in the +-96 sampled-height volume"
ctl command "forceload remove all" >/dev/null
ctl command "forceload add -128 5872 128 6128" >/dev/null
ctl tp 0 100 6000 >/dev/null
ctl wait 40 >/dev/null
BEFORE_WHITE=$(wide_count bone_block 0 6000 96)
echo "before: bone_block in the white_house volume=$BEFORE_WHITE (volume x[-96,95] z[5904,6095] y[32,319], 324 32^3 boxes)"
[ "$BEFORE_WHITE" = 0 ] || fail "bone_block was already in the white_house volume before the place ($BEFORE_WHITE)"
place white_house 0 6000
echo "$REPLY" | grep -q 'Generated structure "mss:white_house" at 0, 100, 6000' \
    || fail "the engine did not place mss:white_house at the anchor: $REPLY"
ctl wait 80 >/dev/null
WHITE=$(wide_count bone_block 0 6000 96)
echo "after: bone_block=$WHITE (start template 1_21_0/white_house carries 140; threshold >= 70)"
[ "$WHITE" -ge 70 ] || fail "mss:white_house placed but only $WHITE bone_block blocks are in the volume (threshold >= 70 of the start template's 140)"

# ---------------------------------------------------------------- leg P: tree_6
say "P. tree_6: moss_block at the anchor"
site 0 6400
BEFORE_T6=$(box_count moss_block 0 6400)
echo "before: moss_block=$BEFORE_T6"
[ "$BEFORE_T6" = 0 ] || fail "moss_block was already in the tree_6 box before the place"
place tree_6 0 6400
echo "$REPLY" | grep -q 'Generated structure "mss:tree_6" at 0, 100, 6400' \
    || fail "the engine did not place mss:tree_6 at the anchor: $REPLY"
T6=$(box_count moss_block 0 6400)
echo "after: moss_block=$T6 (start template 1_21_0/tree_6 carries 34; muddy_mangrove_roots 24 also 0->exact in the legs8 probe)"
[ "$T6" -ge 17 ] || fail "mss:tree_6 placed but only $T6 moss_block blocks are in range (threshold >= 17 of the template's 34)"

# --------------------------------------------------------- leg Q: jungle
say "Q. jungle: stone_bricks in the +-96 sampled-height volume"
ctl command "forceload remove all" >/dev/null
ctl command "forceload add -128 6672 128 6928" >/dev/null
ctl tp 0 100 6800 >/dev/null
ctl wait 40 >/dev/null
BEFORE_JUNG=$(wide_count stone_bricks 0 6800 96)
echo "before: stone_bricks in the jungle volume=$BEFORE_JUNG (volume x[-96,95] z[6704,6895] y[32,319], 324 32^3 boxes)"
[ "$BEFORE_JUNG" = 0 ] || fail "stone_bricks was already in the jungle volume before the place ($BEFORE_JUNG)"
place jungle 0 6800
echo "$REPLY" | grep -q 'Generated structure "mss:jungle" at 0, 100, 6800' \
    || fail "the engine did not place mss:jungle at the anchor: $REPLY"
ctl wait 80 >/dev/null
JUNG=$(wide_count stone_bricks 0 6800 96)
echo "after: stone_bricks=$JUNG (start template 1_21_4/jungle carries 225; threshold >= 112)"
[ "$JUNG" -ge 112 ] || fail "mss:jungle placed but only $JUNG stone_bricks blocks are in the volume (threshold >= 112 of the start template's 225)"

# --------------------------- leg Q2: jungle houses_common double chest
say "Q2. the jungle mss:houses_common double chest loot"
JUNG_CHESTS=""
for bx in -96 -64 -32 0 32 64; do
    for bz in 6704 6736 6768 6800 6832 6864; do
        for y1 in 32 64 96 128 160 192 224 256 288; do
            resp=$(ctl blocks "$bx" "$y1" "$bz" $((bx + 31)) $((y1 + 31)) $((bz + 31)))
            found=$(echo "$resp" | jq -r '.blocks[]? | select(.[3] | startswith("minecraft:chest")) | "\(.[0]) \(.[1]) \(.[2]) \(.[3])"' | tr '\n' ';')
            if [ -n "$found" ]; then JUNG_CHESTS="$JUNG_CHESTS$found"; fi
        done
    done
done
echo "chests in the jungle volume: $JUNG_CHESTS"
HC_UNION="minecraft:gold_nugget minecraft:potato minecraft:bread minecraft:apple minecraft:book minecraft:stick minecraft:emerald minecraft:oak_sapling"
HC_ONLY="minecraft:potato minecraft:book minecraft:stick minecraft:oak_sapling"
HC_POS=""
HC_STACKS=0
HC_IDS=""
HC_DETAIL=""
HC_HALVES=0
HC_AMBIG_POS=""
HC_AMBIG_STACKS=0
HC_AMBIG_IDS=""
HC_AMBIG_DETAIL=""
JUNG_SORTED=$(echo "$JUNG_CHESTS" | tr ';' '\n' | grep -E 'type=(left|right)' | sort -t' ' -k2,2n -k1,1n -k3,3n)
while read -r CX CY CZ rest; do
    [ -n "${CX:-}" ] || continue
    echo "trying jungle double-chest half at $CX $CY $CZ ($rest)"
    JSPAN=""
    JSPAN_BLOCK=""
    for d in "1 0" "-1 0" "0 1" "0 -1" "1 1" "1 -1" "-1 1" "-1 -1" "2 0" "-2 0" "0 2" "0 -2"; do
        set -- $d
        nb=$(ctl block $((CX + $1)) "$CY" $((CZ + $2)) | jq -r '.block // ""')
        case "$nb" in
            minecraft:air|minecraft:moss_carpet|minecraft:short_grass|minecraft:tall_grass|minecraft:snow)
                JSPAN="$((CX + $1)) $((CZ + $2))"; JSPAN_BLOCK="$nb"; break ;;
        esac
    done
    if [ -z "$JSPAN" ]; then echo "no passable stand cell next to the chest at $CX $CY $CZ; skipping"; continue; fi
    read -r JSX JSZ <<<"$JSPAN"
    BELOW=$(ctl block "$JSX" $((CY - 1)) "$JSZ" | jq -r '.block // ""')
    echo "stand cell $JSX $CY $JSZ is $JSPAN_BLOCK below=$BELOW"
    if [ "$JSPAN_BLOCK" = "minecraft:air" ] || [ "$BELOW" = "minecraft:air" ]; then
        echo "floor: $(ctl command "setblock $JSX $((CY - 1)) $JSZ minecraft:stone" | jq -r '.chat | join("\n")')"
    fi
    echo "tp: $(ctl command "tp @s $JSX $CY $JSZ" | jq -r '.chat | join("\n")')"
    ctl wait 5 >/dev/null
    echo "player after tp: $(ctl state | jq -c '.player.position')"
    echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
    INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
    echo "interact: $INTERACT"
    if ! echo "$INTERACT" | grep -q '"screen":"container"' && [ "$JSPAN_BLOCK" != "minecraft:air" ]; then
        echo "clear stand cell: $(ctl command "setblock $JSX $CY $JSZ minecraft:air" | jq -r '.chat | join("\n")')"
        echo "tp: $(ctl command "tp @s $JSX $CY $JSZ" | jq -r '.chat | join("\n")')"
        ctl wait 5 >/dev/null
        echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
        INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
        echo "interact: $INTERACT"
    fi
    if ! echo "$INTERACT" | grep -q '"screen":"container"'; then
        echo "interact with $CX $CY $CZ did not open a container; skipping"
        continue
    fi
    ctl wait 10 >/dev/null
    CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
    JSTACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
    JIDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
    JDETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
    echo "container $CX $CY $CZ -> $JSTACKS stack(s); ids: $JIDS; detail: $JDETAIL"
    ctl close >/dev/null 2>&1 || true
    hc_only_j=0
    in_hc_j=1
    for id in $JIDS; do
        case " $HC_ONLY " in *" $id "*) hc_only_j=1 ;; esac
        case " $HC_UNION " in *" $id "*) ;; *) in_hc_j=0 ;; esac
    done
    if [ "$in_hc_j" = 1 ] && [ "$JSTACKS" -ge 2 ] && [ "$hc_only_j" = 1 ]; then
        HC_HALVES=$((HC_HALVES + 1))
        if [ -z "$HC_POS" ]; then
            HC_POS="$CX $CY $CZ"
            HC_STACKS=$JSTACKS
            HC_IDS=$JIDS
            HC_DETAIL=$JDETAIL
        fi
        echo "the chest at $CX $CY $CZ is a houses_common half: $JSTACKS stack(s) wholly in the carried union with a houses_common-only id"
    elif [ "$in_hc_j" = 1 ] && [ "$JSTACKS" -ge 2 ] && [ -z "$HC_AMBIG_POS" ]; then
        HC_AMBIG_POS="$CX $CY $CZ"
        HC_AMBIG_STACKS=$JSTACKS
        HC_AMBIG_IDS=$JIDS
        HC_AMBIG_DETAIL=$JDETAIL
        echo "the chest at $CX $CY $CZ rolled $JSTACKS stack(s) wholly in the houses_common union but with overlap-only ids: kept as an ambiguous fallback candidate"
    else
        echo "the chest at $CX $CY $CZ rolled $JSTACKS stack(s) ($JIDS), not >= 2 stacks wholly in the houses_common union; continuing"
    fi
done <<<"$JUNG_SORTED"
if [ -z "$HC_POS" ] && [ -n "$HC_AMBIG_POS" ]; then
    if [ "$HC_AMBIG_POS" = "-20 212 6805" ] || [ "$HC_AMBIG_POS" = "-19 212 6805" ]; then
        echo "fallback: the ambiguous candidate is the probe-determined houses_common chest site (-20/-19 212 6805)"
        HC_POS=$HC_AMBIG_POS
        HC_STACKS=$HC_AMBIG_STACKS
        HC_IDS=$HC_AMBIG_IDS
        HC_DETAIL=$HC_AMBIG_DETAIL
        HC_HALVES=1
    else
        echo "fallback: no half rolled a houses_common-only id and the ambiguous candidate is not at the probe site"
    fi
fi
[ -n "$HC_POS" ] || fail "no chest in the jungle volume rolled >= 2 stacks wholly in the mss:houses_common union with a houses_common-only id"
read -r HCX HCY HCZ <<<"$HC_POS"
echo "the mss:houses_common chest at $HCX $HCY $HCZ rolled $HC_STACKS stack(s) wholly in the mss:houses_common union (ids: $HC_IDS; detail: $HC_DETAIL; $HC_HALVES half/halves identified)"

# --------------------------- leg Q3: jungle abandoned double chest
say "Q3. the jungle mss:abandoned double chest loot (both halves)"
AB_UNION="minecraft:rotten_flesh minecraft:bone minecraft:string minecraft:arrow minecraft:gunpowder minecraft:spider_eye minecraft:iron_nugget minecraft:gold_nugget minecraft:iron_ingot minecraft:emerald minecraft:iron_sword"
AB1_STACKS=0; AB1_IDS=""; AB1_DETAIL=""
AB2_STACKS=0; AB2_IDS=""; AB2_DETAIL=""
AB_HALF=0
for ABPOS in "-22 212 6807" "-22 212 6808"; do
    AB_HALF=$((AB_HALF + 1))
    read -r CX CY CZ <<<"$ABPOS"
    echo "trying jungle abandoned double-chest half $AB_HALF at $CX $CY $CZ"
    AB_CHEST=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""')
    echo "the chest at $CX $CY $CZ reads $AB_CHEST"
    case "$AB_CHEST" in
        minecraft:chest*) ;;
        *) fail "the probed abandoned chest site $CX $CY $CZ reads $AB_CHEST, not a chest" ;;
    esac
    ABSPAN=""
    ABSPAN_BLOCK=""
    for d in "1 0" "-1 0" "0 1" "0 -1" "1 1" "1 -1" "-1 1" "-1 -1" "2 0" "-2 0" "0 2" "0 -2"; do
        set -- $d
        nb=$(ctl block $((CX + $1)) "$CY" $((CZ + $2)) | jq -r '.block // ""')
        case "$nb" in
            minecraft:air|minecraft:moss_carpet|minecraft:short_grass|minecraft:tall_grass|minecraft:snow)
                ABSPAN="$((CX + $1)) $((CZ + $2))"; ABSPAN_BLOCK="$nb"; break ;;
        esac
    done
    [ -n "$ABSPAN" ] || fail "no passable stand cell next to the abandoned chest at $CX $CY $CZ"
    read -r ASX ASZ <<<"$ABSPAN"
    BELOW=$(ctl block "$ASX" $((CY - 1)) "$ASZ" | jq -r '.block // ""')
    echo "stand cell $ASX $CY $ASZ is $ABSPAN_BLOCK below=$BELOW"
    if [ "$ABSPAN_BLOCK" = "minecraft:air" ] || [ "$BELOW" = "minecraft:air" ]; then
        echo "floor: $(ctl command "setblock $ASX $((CY - 1)) $ASZ minecraft:stone" | jq -r '.chat | join("\n")')"
    fi
    echo "tp: $(ctl command "tp @s $ASX $CY $ASZ" | jq -r '.chat | join("\n")')"
    ctl wait 5 >/dev/null
    echo "player after tp: $(ctl state | jq -c '.player.position')"
    echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
    INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
    echo "interact: $INTERACT"
    if ! echo "$INTERACT" | grep -q '"screen":"container"' && [ "$ABSPAN_BLOCK" != "minecraft:air" ]; then
        echo "clear stand cell: $(ctl command "setblock $ASX $CY $ASZ minecraft:air" | jq -r '.chat | join("\n")')"
        echo "tp: $(ctl command "tp @s $ASX $CY $ASZ" | jq -r '.chat | join("\n")')"
        ctl wait 5 >/dev/null
        echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
        INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
        echo "interact: $INTERACT"
    fi
    echo "$INTERACT" | grep -q '"screen":"container"' \
        || fail "interact with the abandoned chest at $CX $CY $CZ did not open a container"
    ctl wait 10 >/dev/null
    CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
    ABSTACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
    ABIDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
    ABDETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
    echo "container $CX $CY $CZ -> $ABSTACKS stack(s); ids: $ABIDS; detail: $ABDETAIL"
    ctl close >/dev/null 2>&1 || true
    [ "$ABSTACKS" -ge 2 ] || fail "the abandoned chest half at $CX $CY $CZ rolled only $ABSTACKS stack(s) (threshold >= 2 per half)"
    for id in $ABIDS; do
        case " $AB_UNION " in
            *" $id "*) ;;
            *) fail "the abandoned chest half at $CX $CY $CZ rolled $id, which is outside the carried mss:abandoned union" ;;
        esac
    done
    echo "the mss:abandoned chest half at $CX $CY $CZ rolled $ABSTACKS stack(s) wholly in the mss:abandoned union (ids: $ABIDS; detail: $ABDETAIL)"
    if [ "$AB_HALF" = 1 ]; then
        AB1_STACKS=$ABSTACKS; AB1_IDS=$ABIDS; AB1_DETAIL=$ABDETAIL
    else
        AB2_STACKS=$ABSTACKS; AB2_IDS=$ABIDS; AB2_DETAIL=$ABDETAIL
    fi
done

# --------------------------- leg O2: fresh white_house at 0/7200 + HU chest
say "O2. white_house at the fresh site 0/7200: bone_block, then its houses_uncommon chest"
ctl command "forceload remove all" >/dev/null
ctl command "forceload add -128 7072 128 7328" >/dev/null
ctl tp 0 100 7200 >/dev/null
ctl wait 40 >/dev/null
BEFORE_WHITE2=$(wide_count bone_block 0 7200 96)
echo "before: bone_block in the white_house@7200 volume=$BEFORE_WHITE2 (volume x[-96,95] z[7104,7295] y[32,319], 324 32^3 boxes)"
[ "$BEFORE_WHITE2" = 0 ] || fail "bone_block was already in the white_house@7200 volume before the place ($BEFORE_WHITE2)"
place white_house 0 7200
echo "$REPLY" | grep -q 'Generated structure "mss:white_house" at 0, 100, 7200' \
    || fail "the engine did not place mss:white_house at 0/7200: $REPLY"
ctl wait 80 >/dev/null
WHITE2=$(wide_count bone_block 0 7200 96)
echo "after: bone_block=$WHITE2 (start template 1_21_0/white_house carries 140; threshold >= 70)"
[ "$WHITE2" -ge 70 ] || fail "mss:white_house placed at 0/7200 but only $WHITE2 bone_block blocks are in the volume (threshold >= 70 of the start template's 140)"
WHITE_CHESTS=""
for bx in -96 -64 -32 0 32 64; do
    for bz in 7104 7136 7168 7200 7232 7264; do
        for y1 in 32 64 96 128 160 192 224 256 288; do
            resp=$(ctl blocks "$bx" "$y1" "$bz" $((bx + 31)) $((y1 + 31)) $((bz + 31)))
            found=$(echo "$resp" | jq -r '.blocks[]? | select(.[3] | startswith("minecraft:chest")) | "\(.[0]) \(.[1]) \(.[2]) \(.[3])"' | tr '\n' ';')
            if [ -n "$found" ]; then WHITE_CHESTS="$WHITE_CHESTS$found"; fi
        done
    done
done
echo "chests in the white_house@7200 volume: $WHITE_CHESTS"
WHITE_HU_UNION="minecraft:charcoal minecraft:coal minecraft:iron_ingot minecraft:gold_nugget minecraft:bread minecraft:cooked_chicken minecraft:flint_and_steel minecraft:emerald minecraft:clock minecraft:compass minecraft:leather_chestplate minecraft:golden_apple minecraft:book minecraft:enchanted_book minecraft:potion minecraft:iron_sword minecraft:ender_pearl minecraft:diamond"
WHITE_HU_ONLY="minecraft:charcoal minecraft:coal minecraft:bread minecraft:cooked_chicken minecraft:flint_and_steel minecraft:clock minecraft:compass minecraft:leather_chestplate minecraft:golden_apple minecraft:book minecraft:enchanted_book minecraft:potion minecraft:iron_sword minecraft:ender_pearl"
WHITE_POS=""
WHITE_STACKS=0
WHITE_IDS=""
WHITE_DETAIL=""
WHITE_AMBIG_POS=""
WHITE_AMBIG_STACKS=0
WHITE_AMBIG_IDS=""
WHITE_AMBIG_DETAIL=""
WHITE_SORTED=$(echo "$WHITE_CHESTS" | tr ';' '\n' | grep 'type=single' | sort -t' ' -k2,2n -k1,1n -k3,3n)
while read -r CX CY CZ rest; do
    [ -n "${CX:-}" ] || continue
    [ -n "$WHITE_POS" ] && break
    echo "trying white_house@7200 chest at $CX $CY $CZ"
    WSPOT=""; WSPOT_BLOCK=""
    for d in "1 0" "-1 0" "0 1" "0 -1" "1 1" "1 -1" "-1 1" "-1 -1" "2 0" "-2 0" "0 2" "0 -2"; do
        set -- $d
        nb=$(ctl block $((CX + $1)) "$CY" $((CZ + $2)) | jq -r '.block // ""')
        case "$nb" in
            minecraft:air|minecraft:moss_carpet|minecraft:short_grass|minecraft:tall_grass|minecraft:snow)
                WSPOT="$((CX + $1)) $((CZ + $2))"; WSPOT_BLOCK="$nb"; break ;;
        esac
    done
    if [ -z "$WSPOT" ]; then echo "no passable stand cell next to the chest at $CX $CY $CZ; skipping"; continue; fi
    read -r WSX WSZ <<<"$WSPOT"
    BELOW=$(ctl block "$WSX" $((CY - 1)) "$WSZ" | jq -r '.block // ""')
    echo "stand cell $WSX $CY $WSZ is $WSPOT_BLOCK below=$BELOW"
    if [ "$WSPOT_BLOCK" = "minecraft:air" ] || [ "$BELOW" = "minecraft:air" ]; then
        echo "floor: $(ctl command "setblock $WSX $((CY - 1)) $WSZ minecraft:stone" | jq -r '.chat | join("\n")')"
    fi
    echo "tp: $(ctl command "tp @s $WSX $CY $WSZ" | jq -r '.chat | join("\n")')"
    ctl wait 5 >/dev/null
    echo "player after tp: $(ctl state | jq -c '.player.position')"
    echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
    INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
    echo "interact: $INTERACT"
    if ! echo "$INTERACT" | grep -q '"screen":"container"' && [ "$WSPOT_BLOCK" != "minecraft:air" ]; then
        echo "clear stand cell: $(ctl command "setblock $WSX $CY $WSZ minecraft:air" | jq -r '.chat | join("\n")')"
        echo "tp: $(ctl command "tp @s $WSX $CY $WSZ" | jq -r '.chat | join("\n")')"
        ctl wait 5 >/dev/null
        echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
        INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
        echo "interact: $INTERACT"
    fi
    if ! echo "$INTERACT" | grep -q '"screen":"container"'; then
        echo "interact with $CX $CY $CZ did not open a container; skipping"
        continue
    fi
    ctl wait 10 >/dev/null
    CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
    WSTACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
    WIDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
    WDETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
    echo "container $CX $CY $CZ -> $WSTACKS stack(s); ids: $WIDS; detail: $WDETAIL"
    ctl close >/dev/null 2>&1 || true
    hu_only_w=0
    in_hu_w=1
    for id in $WIDS; do
        case " $WHITE_HU_ONLY " in *" $id "*) hu_only_w=1 ;; esac
        case " $WHITE_HU_UNION " in *" $id "*) ;; *) in_hu_w=0 ;; esac
    done
    if [ "$in_hu_w" = 1 ] && [ "$WSTACKS" -ge 2 ] && [ "$hu_only_w" = 1 ]; then
        WHITE_POS="$CX $CY $CZ"
        WHITE_STACKS=$WSTACKS
        WHITE_IDS=$WIDS
        WHITE_DETAIL=$WDETAIL
    elif [ "$in_hu_w" = 1 ] && [ "$WSTACKS" -ge 2 ] && [ -z "$WHITE_AMBIG_POS" ]; then
        WHITE_AMBIG_POS="$CX $CY $CZ"
        WHITE_AMBIG_STACKS=$WSTACKS
        WHITE_AMBIG_IDS=$WIDS
        WHITE_AMBIG_DETAIL=$WDETAIL
        echo "the chest at $CX $CY $CZ rolled $WSTACKS stack(s) wholly in the houses_uncommon union but with overlap-only ids: kept as an ambiguous fallback candidate"
    else
        echo "the chest at $CX $CY $CZ rolled $WSTACKS stack(s) ($WIDS), not >= 2 stacks wholly in the houses_uncommon union; continuing"
    fi
done <<<"$WHITE_SORTED"
if [ -z "$WHITE_POS" ] && [ -n "$WHITE_AMBIG_POS" ]; then
    if [ "$WHITE_AMBIG_POS" = "-1 250 7194" ]; then
        echo "fallback: the ambiguous candidate is the probe-determined houses_uncommon chest site (-1/250/7194)"
    else
        echo "fallback: no chest rolled a houses_uncommon-only id; using the first overlap-only candidate"
    fi
    WHITE_POS=$WHITE_AMBIG_POS
    WHITE_STACKS=$WHITE_AMBIG_STACKS
    WHITE_IDS=$WHITE_AMBIG_IDS
    WHITE_DETAIL=$WHITE_AMBIG_DETAIL
fi
[ -n "$WHITE_POS" ] || fail "no chest in the white_house@7200 volume rolled >= 2 stacks wholly in the mss:houses_uncommon union"
read -r WHX WHY WHZ <<<"$WHITE_POS"
echo "the mss:houses_uncommon chest at $WHX $WHY $WHZ rolled $WHITE_STACKS stack(s) wholly in the mss:houses_uncommon union (ids: $WHITE_IDS; detail: $WHITE_DETAIL)"

# ---------------------------------------------------------------- leg R: tree_7
say "R. tree_7: oak_wood at the anchor"
site 0 7600
BEFORE_T7=$(box_count oak_wood 0 7600)
echo "before: oak_wood=$BEFORE_T7"
[ "$BEFORE_T7" = 0 ] || fail "oak_wood was already in the tree_7 box before the place"
place tree_7 0 7600
echo "$REPLY" | grep -q 'Generated structure "mss:tree_7" at 0, 100, 7600' \
    || fail "the engine did not place mss:tree_7 at the anchor: $REPLY"
T7=$(box_count oak_wood 0 7600)
echo "after: oak_wood=$T7 (start template 1_21_0/tree_7 carries 35; moss_block 23, coarse_dirt 44, podzol 21 also 0->exact in the legs9 probe)"
[ "$T7" -ge 18 ] || fail "mss:tree_7 placed but only $T7 oak_wood blocks are in range (threshold >= 18 of the template's 35)"

# --------------------------------------------------------- leg S: red_sand
say "S. red_sand: black_terracotta in the +-96 sampled-height volume"
ctl command "forceload remove all" >/dev/null
ctl command "forceload add -128 7872 128 8128" >/dev/null
ctl tp 0 100 8000 >/dev/null
ctl wait 40 >/dev/null
BEFORE_RS=$(wide_count black_terracotta 0 8000 96)
echo "before: black_terracotta in the red_sand volume=$BEFORE_RS (volume x[-96,95] z[7904,8095] y[32,319], 324 32^3 boxes)"
[ "$BEFORE_RS" = 0 ] || fail "black_terracotta was already in the red_sand volume before the place ($BEFORE_RS)"
place red_sand 0 8000
echo "$REPLY" | grep -q 'Generated structure "mss:red_sand" at 0, 100, 8000' \
    || fail "the engine did not place mss:red_sand at the anchor: $REPLY"
ctl wait 80 >/dev/null
REDSAND=$(wide_count black_terracotta 0 8000 96)
echo "after: black_terracotta=$REDSAND (start template 1_21_5/red_sand carries 129, side piece 0; threshold >= 65)"
[ "$REDSAND" -ge 65 ] || fail "mss:red_sand placed but only $REDSAND black_terracotta blocks are in the volume (threshold >= 65 of the start template's 129)"

# ---------------------------------------------------------------- leg T: tree_8
say "T. tree_8: oak_wood at the anchor"
site 0 8400
BEFORE_T8=$(box_count oak_wood 0 8400)
echo "before: oak_wood=$BEFORE_T8"
[ "$BEFORE_T8" = 0 ] || fail "oak_wood was already in the tree_8 box before the place"
place tree_8 0 8400
echo "$REPLY" | grep -q 'Generated structure "mss:tree_8" at 0, 100, 8400' \
    || fail "the engine did not place mss:tree_8 at the anchor: $REPLY"
T8=$(box_count oak_wood 0 8400)
echo "after: oak_wood=$T8 (start template 1_21_0/tree_8 carries 58; moss_block 20, spruce_fence 26, spruce_slab 25, cobblestone 50 also 0->exact in the legs10 probe)"
[ "$T8" -ge 29 ] || fail "mss:tree_8 placed but only $T8 oak_wood blocks are in range (threshold >= 29 of the template's 58)"

# --------------------------------------------------------- leg U: large_tower
say "U. large_tower: stripped_oak_wood in the +-96 sampled-height volume"
ctl command "forceload remove all" >/dev/null
ctl command "forceload add -128 8672 128 8928" >/dev/null
ctl tp 0 100 8800 >/dev/null
ctl wait 40 >/dev/null
BEFORE_LT=$(wide_count stripped_oak_wood 0 8800 96)
echo "before: stripped_oak_wood in the large_tower volume=$BEFORE_LT (volume x[-96,95] z[8704,8895] y[32,319], 324 32^3 boxes)"
[ "$BEFORE_LT" = 0 ] || fail "stripped_oak_wood was already in the large_tower volume before the place ($BEFORE_LT)"
place large_tower 0 8800
echo "$REPLY" | grep -q 'Generated structure "mss:large_tower" at 0, 100, 8800' \
    || fail "the engine did not place mss:large_tower at the anchor: $REPLY"
ctl wait 80 >/dev/null
LT=$(wide_count stripped_oak_wood 0 8800 96)
echo "after: stripped_oak_wood=$LT (start template 1_21_9/large_tower carries 273, top and side/lower pieces 0; threshold >= 137; stripped_spruce_wood 1228 = 423 start + 805 top also 0->exact in the legs10 probe)"
[ "$LT" -ge 137 ] || fail "mss:large_tower placed but only $LT stripped_oak_wood blocks are in the volume (threshold >= 137 of the start template's 273)"

# ---------------------------------------------------------------- leg V: mangrove
say "V. mangrove: mangrove_roots at the anchor"
site 0 9200
centre_top 0 9200 mangrove9200-before
BEFORE_MG=$(box_count mangrove_roots 0 9200)
echo "before: mangrove_roots=$BEFORE_MG"
[ "$BEFORE_MG" = 0 ] || fail "mangrove_roots was already in the mangrove box before the place"
place mangrove 0 9200
echo "$REPLY" | grep -q 'Generated structure "mss:mangrove" at 0, 100, 9200' \
    || fail "the engine did not place mss:mangrove at the anchor: $REPLY"
centre_top 0 9200 mangrove9200-after
MG=$(box_count mangrove_roots 0 9200)
echo "after: mangrove_roots=$MG (start template 1_21_4/mangrove carries 118, top piece 5; threshold >= 59)"
[ "$MG" -ge 59 ] || fail "mss:mangrove placed but only $MG mangrove_roots blocks are in range (threshold >= 59 of the start template's 118)"

# --------------------------- leg V2: mangrove houses_rare single
say "V2. the mangrove mss:houses_rare single chest loot (probe-determined site -3/228/9193)"
MG_HR_UNION="minecraft:candle minecraft:lantern minecraft:clock minecraft:compass minecraft:name_tag minecraft:gold_nugget minecraft:string minecraft:iron_ingot minecraft:gold_ingot minecraft:diamond minecraft:lapis_lazuli minecraft:redstone minecraft:redstone_block minecraft:book minecraft:enchanted_book minecraft:golden_apple minecraft:experience_bottle minecraft:diamond_sword minecraft:saddle minecraft:enchanted_golden_apple"
MG_HR_ONLY="minecraft:candle minecraft:lantern minecraft:name_tag minecraft:redstone_block minecraft:enchanted_golden_apple minecraft:experience_bottle minecraft:diamond_sword minecraft:saddle minecraft:redstone minecraft:lapis_lazuli"
read -r CX CY CZ <<<"-3 228 9193"
MG_HBLOCK=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""')
echo "the houses_rare single at $CX $CY $CZ reads $MG_HBLOCK"
case "$MG_HBLOCK" in
    minecraft:chest*) ;;
    *) fail "the probed houses_rare single site $CX $CY $CZ reads $MG_HBLOCK, not a chest" ;;
esac
MG_HSPOT=""; MG_HSPOT_BLOCK=""
for d in "1 0" "-1 0" "0 1" "0 -1" "1 1" "1 -1" "-1 1" "-1 -1" "2 0" "-2 0" "0 2" "0 -2"; do
    set -- $d
    nb=$(ctl block $((CX + $1)) "$CY" $((CZ + $2)) | jq -r '.block // ""')
    case "$nb" in
        minecraft:air|minecraft:moss_carpet|minecraft:short_grass|minecraft:tall_grass|minecraft:snow)
            MG_HSPOT="$((CX + $1)) $((CZ + $2))"; MG_HSPOT_BLOCK="$nb"; break ;;
    esac
done
[ -n "$MG_HSPOT" ] || fail "no passable stand cell next to the mangrove houses_rare single at $CX $CY $CZ"
read -r MGHSX MGHSZ <<<"$MG_HSPOT"
BELOW=$(ctl block "$MGHSX" $((CY - 1)) "$MGHSZ" | jq -r '.block // ""')
echo "stand cell $MGHSX $CY $MGHSZ is $MG_HSPOT_BLOCK below=$BELOW"
if [ "$BELOW" = "minecraft:air" ]; then
    echo "floor: $(ctl command "setblock $MGHSX $((CY - 1)) $MGHSZ minecraft:stone" | jq -r '.chat | join("\n")')"
fi
echo "tp: $(ctl command "tp @s $MGHSX $CY $MGHSZ" | jq -r '.chat | join("\n")')"
ctl wait 5 >/dev/null
echo "player after tp: $(ctl state | jq -c '.player.position')"
echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
echo "interact: $INTERACT"
echo "$INTERACT" | grep -q '"screen":"container"' \
    || fail "interact with the mangrove houses_rare single at $CX $CY $CZ did not open a container (stand cell $MGHSX $CY $MGHSZ)"
MG_HSTATE=$(echo "$INTERACT" | jq -r '.block.state // ""')
echo "the houses_rare single state from the interact reply: $MG_HSTATE"
case "$MG_HSTATE" in
    *type=single*) ;;
    *) fail "the chest at $CX $CY $CZ reads state $MG_HSTATE, not type=single" ;;
esac
ctl wait 10 >/dev/null
CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
MG_HSTACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
MG_HIDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
MG_HDETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
echo "container $CX $CY $CZ -> $MG_HSTACKS stack(s); ids: $MG_HIDS; detail: $MG_HDETAIL"
ctl close >/dev/null 2>&1 || true
[ "$MG_HSTACKS" -ge 6 ] || fail "the mangrove houses_rare single at $CX $CY $CZ rolled only $MG_HSTACKS stack(s) (pools roll 2..4 + 4..7 with no empty entry, so >= 6)"
for id in $MG_HIDS; do
    case " $MG_HR_UNION " in
        *" $id "*) ;;
        *) fail "the mangrove houses_rare single at $CX $CY $CZ rolled $id, which is outside the carried mss:houses_rare union" ;;
    esac
done
MG_HR_DISTINCTIVE=""
for id in $MG_HIDS; do
    case " $MG_HR_ONLY " in *" $id "*) MG_HR_DISTINCTIVE=1 ;; esac
done
if [ -z "$MG_HR_DISTINCTIVE" ]; then
    echo "the chest at $CX $CY $CZ rolled no houses_rare-only id (overlap-only roll); the chest is still identified as the template [13,42,13] houses_rare single by the legs12 probe mapping (exact template neighbourhood)"
else
    echo "the chest at $CX $CY $CZ rolled a houses_rare-only id as well"
fi
read -r MGHRX MGHRY MGHRZ <<<"$CX $CY $CZ"
echo "the mangrove mss:houses_rare single at $MGHRX $MGHRY $MGHRZ rolled $MG_HSTACKS stack(s) wholly in the mss:houses_rare union (ids: $MG_HIDS; detail: $MG_HDETAIL)"

# --------------------------------------------------------- leg W: muddy_water_hole
say "W. muddy_water_hole: black_terracotta in the +-96 sampled-height volume"
ctl command "forceload remove all" >/dev/null
ctl command "forceload add -128 9472 128 9728" >/dev/null
ctl tp 0 100 9600 >/dev/null
ctl wait 40 >/dev/null
centre_top 0 9600 muddy9600-before
BEFORE_MUD=$(wide_count black_terracotta 0 9600 96)
echo "before: black_terracotta in the muddy_water_hole volume=$BEFORE_MUD (volume x[-96,95] z[9504,9695] y[32,319], 324 32^3 boxes)"
[ "$BEFORE_MUD" = 0 ] || fail "black_terracotta was already in the muddy_water_hole volume before the place ($BEFORE_MUD)"
place muddy_water_hole 0 9600
echo "$REPLY" | grep -q 'Generated structure "mss:muddy_water_hole" at 0, 100, 9600' \
    || fail "the engine did not place mss:muddy_water_hole at the anchor: $REPLY"
ctl wait 80 >/dev/null
centre_top 0 9600 muddy9600-after
MUD=$(wide_count black_terracotta 0 9600 96)
echo "after: black_terracotta=$MUD (start template 1_21_0/muddy_water_hole carries 755, top 55 + side_1 147 + side_2 51; threshold >= 378)"
[ "$MUD" -ge 378 ] || fail "mss:muddy_water_hole placed but only $MUD black_terracotta blocks are in the volume (threshold >= 378 of the start template's 755)"

# --------------------------- leg U2: large_tower crystal singles
say "U2. the large_tower mss:crystal singles (template-mapped sites): first roll >= 4 stacks wholly in the crystal union is the ride"
ctl command "forceload remove all" >/dev/null
ctl command "forceload add -128 8672 128 8928" >/dev/null
ctl tp 0 100 8800 >/dev/null
ctl wait 40 >/dev/null
LT_CRYSTAL_UNION="minecraft:iron_ingot minecraft:gold_ingot minecraft:emerald minecraft:diamond minecraft:amethyst_shard minecraft:amethyst_block minecraft:tinted_glass minecraft:experience_bottle minecraft:spyglass minecraft:iron_nugget minecraft:gold_nugget minecraft:lapis_lazuli minecraft:echo_shard"
LT_CRYSTAL_ONLY="minecraft:amethyst_shard minecraft:amethyst_block minecraft:tinted_glass minecraft:experience_bottle minecraft:spyglass minecraft:lapis_lazuli minecraft:echo_shard"
LT_CC_POS=""; LT_CC_STACKS=0; LT_CC_IDS=""; LT_CC_DETAIL=""
for LT_CPOS in "-12 261 8799" "-12 277 8791"; do
    [ -n "$LT_CC_POS" ] && break
    read -r CX CY CZ <<<"$LT_CPOS"
    echo "trying large_tower crystal single at $CX $CY $CZ"
    LT_CBLOCK=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""')
    echo "the chest at $CX $CY $CZ reads $LT_CBLOCK"
    case "$LT_CBLOCK" in
        minecraft:chest*) ;;
        *) fail "the probed crystal single site $CX $CY $CZ reads $LT_CBLOCK, not a chest" ;;
    esac
    CSPOT=""; CSPOT_BLOCK=""
    for d in "1 0" "-1 0" "0 1" "0 -1" "1 1" "1 -1" "-1 1" "-1 -1" "2 0" "-2 0" "0 2" "0 -2"; do
        set -- $d
        nb=$(ctl block $((CX + $1)) "$CY" $((CZ + $2)) | jq -r '.block // ""')
        case "$nb" in
            minecraft:air|minecraft:moss_carpet|minecraft:short_grass|minecraft:tall_grass|minecraft:snow)
                CSPOT="$((CX + $1)) $((CZ + $2))"; CSPOT_BLOCK="$nb"; break ;;
        esac
    done
    [ -n "$CSPOT" ] || fail "no passable stand cell next to the crystal single at $CX $CY $CZ"
    read -r CSX CSZ <<<"$CSPOT"
    BELOW=$(ctl block "$CSX" $((CY - 1)) "$CSZ" | jq -r '.block // ""')
    echo "stand cell $CSX $CY $CSZ is $CSPOT_BLOCK below=$BELOW"
    if [ "$BELOW" = "minecraft:air" ]; then
        echo "floor: $(ctl command "setblock $CSX $((CY - 1)) $CSZ minecraft:stone" | jq -r '.chat | join("\n")')"
    fi
    echo "tp: $(ctl command "tp @s $CSX $CY $CSZ" | jq -r '.chat | join("\n")')"
    ctl wait 5 >/dev/null
    echo "player after tp: $(ctl state | jq -c '.player.position')"
    echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
    INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
    echo "interact: $INTERACT"
    if ! echo "$INTERACT" | grep -q '"screen":"container"'; then
        echo "interact with the crystal single at $CX $CY $CZ did not open a container (stand cell $CSX $CY $CSZ); trying the next probed crystal single"
        continue
    fi
    ctl wait 10 >/dev/null
    CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
    CSTACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
    CIDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
    CDETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
    echo "container $CX $CY $CZ -> $CSTACKS stack(s); ids: $CIDS; detail: $CDETAIL"
    ctl close >/dev/null 2>&1 || true
    [ "$CSTACKS" -ge 4 ] || fail "the crystal single at $CX $CY $CZ rolled only $CSTACKS stack(s) (mss:crystal pools roll 3..5 + 1..2, so >= 4)"
    for id in $CIDS; do
        case " $LT_CRYSTAL_UNION " in
            *" $id "*) ;;
            *) fail "the crystal single at $CX $CY $CZ rolled $id, which is not in the carried mss:crystal table" ;;
        esac
    done
    distinctive=""
    for id in $CIDS; do
        case " $LT_CRYSTAL_ONLY " in *" $id "*) distinctive=1 ;; esac
    done
    if [ -z "$distinctive" ]; then
        echo "the chest at $CX $CY $CZ rolled no crystal-only id (overlap-only roll); the chest is still identified as the template crystal single by the exact -(24)/+(231)/+(8776) mapping of all 23 tower chests"
    else
        echo "the chest at $CX $CY $CZ rolled a crystal-only id as well"
    fi
    LT_CC_POS="$CX $CY $CZ"; LT_CC_STACKS=$CSTACKS; LT_CC_IDS=$CIDS; LT_CC_DETAIL=$CDETAIL
done
[ -n "$LT_CC_POS" ] || fail "no probed large_tower crystal single rolled >= 4 stacks wholly in the mss:crystal union"
read -r LTCCX LTCCY LTCCZ <<<"$LT_CC_POS"
echo "the mss:crystal single at $LTCCX $LTCCY $LTCCZ rolled $LT_CC_STACKS stack(s) wholly in the mss:crystal union (ids: $LT_CC_IDS; detail: $LT_CC_DETAIL)"

# --------------------------- leg U3: large_tower rare double
say "U3. the large_tower mss:rare double chest loot (left half probed stand; right half tried at every passable stand cell)"
LT_RARE_UNION="minecraft:diamond minecraft:iron_ingot minecraft:gold_ingot minecraft:emerald minecraft:golden_apple minecraft:enchanted_golden_apple minecraft:netherite_scrap minecraft:totem_of_undying minecraft:heart_of_the_sea minecraft:saddle minecraft:iron_horse_armor minecraft:golden_horse_armor minecraft:diamond_horse_armor minecraft:trident minecraft:diamond_sword minecraft:diamond_boots minecraft:diamond_chestplate minecraft:diamond_leggings minecraft:diamond_helmet minecraft:diamond_pickaxe minecraft:iron_sword minecraft:iron_chestplate minecraft:iron_helmet minecraft:iron_leggings minecraft:iron_boots minecraft:iron_pickaxe minecraft:book minecraft:enchanted_book"
LT_R1_STACKS=0; LT_R1_IDS=""; LT_R1_DETAIL=""
LT_R2_STACKS=0; LT_R2_IDS=""; LT_R2_DETAIL=""; LT_R2_OPENED=0
# left half at the probe-determined site/stand cell
read -r CX CY CZ <<<"-11 256 8796"
LT_LBLOCK=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""')
echo "the rare double left half at $CX $CY $CZ reads $LT_LBLOCK"
case "$LT_LBLOCK" in
    minecraft:chest*) ;;
    *) fail "the probed rare double left site $CX $CY $CZ reads $LT_LBLOCK, not a chest" ;;
esac
echo "stand cell -11 256 8795 is $(ctl block -11 256 8795 | jq -r '.block // ""') below=$(ctl block -11 255 8795 | jq -r '.block // ""')"
echo "tp: $(ctl command "tp @s -11 256 8795" | jq -r '.chat | join("\n")')"
ctl wait 5 >/dev/null
echo "player after tp: $(ctl state | jq -c '.player.position')"
echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
echo "interact: $INTERACT"
echo "$INTERACT" | grep -q '"screen":"container"' \
    || fail "interact with the rare double left half at $CX $CY $CZ did not open a container from the probed stand cell -11 256 8795"
ctl wait 10 >/dev/null
CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
LT_R1_STACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
LT_R1_IDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
LT_R1_DETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
echo "container $CX $CY $CZ -> $LT_R1_STACKS stack(s); ids: $LT_R1_IDS; detail: $LT_R1_DETAIL"
ctl close >/dev/null 2>&1 || true
[ "$LT_R1_STACKS" -ge 3 ] || fail "the rare double left half at $CX $CY $CZ rolled only $LT_R1_STACKS stack(s) (mss:rare rolls uniform 3..7, so >= 3)"
for id in $LT_R1_IDS; do
    case " $LT_RARE_UNION " in
        *" $id "*) ;;
        *) fail "the rare double left half at $CX $CY $CZ rolled $id, which is not in the carried mss:rare union" ;;
    esac
done
echo "the mss:rare double left half at $CX $CY $CZ rolled $LT_R1_STACKS stack(s) wholly in the mss:rare union (ids: $LT_R1_IDS; detail: $LT_R1_DETAIL)"
# right half: try every passable stand cell until one opens it
read -r CX CY CZ <<<"-11 256 8797"
LT_RBLOCK=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""')
echo "the rare double right half at $CX $CY $CZ reads $LT_RBLOCK"
case "$LT_RBLOCK" in
    minecraft:chest*) ;;
    *) fail "the probed rare double right site $CX $CY $CZ reads $LT_RBLOCK, not a chest" ;;
esac
for d in "1 0" "-1 0" "0 1" "0 -1" "1 1" "1 -1" "-1 1" "-1 -1" "2 0" "-2 0" "0 2" "0 -2"; do
    [ "$LT_R2_OPENED" = 0 ] || break
    set -- $d
    nb=$(ctl block $((CX + $1)) "$CY" $((CZ + $2)) | jq -r '.block // ""')
    case "$nb" in
        minecraft:air|minecraft:moss_carpet|minecraft:short_grass|minecraft:tall_grass|minecraft:snow) ;;
        *) continue ;;
    esac
    SX=$((CX + $1)); SZ=$((CZ + $2))
    BELOW=$(ctl block "$SX" $((CY - 1)) "$SZ" | jq -r '.block // ""')
    echo "trying right-half stand cell $SX $CY $SZ = $nb below=$BELOW"
    if [ "$BELOW" = "minecraft:air" ]; then
        echo "floor: $(ctl command "setblock $SX $((CY - 1)) $SZ minecraft:stone" | jq -r '.chat | join("\n")')"
    fi
    echo "tp: $(ctl command "tp @s $SX $CY $SZ" | jq -r '.chat | join("\n")')"
    ctl wait 5 >/dev/null
    echo "player after tp: $(ctl state | jq -c '.player.position')"
    echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ" || true)"
    INTERACT=$(ctl interact "$CX" "$CY" "$CZ" || true)
    echo "interact: $INTERACT"
    if ! echo "$INTERACT" | grep -q '"screen":"container"'; then
        echo "that stand cell did not open the right half; trying the next passable cell"
        continue
    fi
    ctl wait 10 >/dev/null
    CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
    LT_R2_STACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
    LT_R2_IDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
    LT_R2_DETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
    echo "container $CX $CY $CZ -> $LT_R2_STACKS stack(s); ids: $LT_R2_IDS; detail: $LT_R2_DETAIL"
    ctl close >/dev/null 2>&1 || true
    [ "$LT_R2_STACKS" -ge 3 ] || fail "the rare double right half at $CX $CY $CZ rolled only $LT_R2_STACKS stack(s) (mss:rare rolls uniform 3..7, so >= 3)"
    for id in $LT_R2_IDS; do
        case " $LT_RARE_UNION " in
            *" $id "*) ;;
            *) fail "the rare double right half at $CX $CY $CZ rolled $id, which is not in the carried mss:rare union" ;;
        esac
    done
    LT_R2_OPENED=1
    echo "the mss:rare double right half at $CX $CY $CZ rolled $LT_R2_STACKS stack(s) wholly in the mss:rare union from stand cell $SX $CY $SZ (ids: $LT_R2_IDS; detail: $LT_R2_DETAIL)"
done
if [ "$LT_R2_OPENED" = 0 ]; then
    echo "no passable stand cell opened the rare double right half at -11 256 8797 (the legs11 probe container read of that half rolled 18 stacks wholly in the mss:rare union); the left half above is the asserted ride"
fi

# --------------------------- leg U4: large_tower houses_uncommon double
say "U4. the large_tower mss:houses_uncommon double chest loot (both halves)"
LT_HU_UNION="minecraft:charcoal minecraft:coal minecraft:iron_ingot minecraft:gold_nugget minecraft:bread minecraft:cooked_chicken minecraft:flint_and_steel minecraft:emerald minecraft:clock minecraft:compass minecraft:leather_chestplate minecraft:golden_apple minecraft:book minecraft:enchanted_book minecraft:potion minecraft:iron_sword minecraft:ender_pearl minecraft:diamond"
LT_HU1_STACKS=0; LT_HU1_IDS=""; LT_HU1_DETAIL=""
LT_HU2_STACKS=0; LT_HU2_IDS=""; LT_HU2_DETAIL=""
LT_HU_HALF=0
for LT_HPOS in "-13 268 8793" "-13 268 8794"; do
    LT_HU_HALF=$((LT_HU_HALF + 1))
    read -r CX CY CZ <<<"$LT_HPOS"
    echo "trying large_tower houses_uncommon double-chest half $LT_HU_HALF at $CX $CY $CZ"
    LT_HBLOCK=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""')
    echo "the chest at $CX $CY $CZ reads $LT_HBLOCK"
    case "$LT_HBLOCK" in
        minecraft:chest*) ;;
        *) fail "the probed houses_uncommon chest site $CX $CY $CZ reads $LT_HBLOCK, not a chest" ;;
    esac
    HSPOT=""; HSPOT_BLOCK=""
    for d in "1 0" "-1 0" "0 1" "0 -1" "1 1" "1 -1" "-1 1" "-1 -1" "2 0" "-2 0" "0 2" "0 -2"; do
        set -- $d
        nb=$(ctl block $((CX + $1)) "$CY" $((CZ + $2)) | jq -r '.block // ""')
        case "$nb" in
            minecraft:air|minecraft:moss_carpet|minecraft:short_grass|minecraft:tall_grass|minecraft:snow)
                HSPOT="$((CX + $1)) $((CZ + $2))"; HSPOT_BLOCK="$nb"; break ;;
        esac
    done
    [ -n "$HSPOT" ] || fail "no passable stand cell next to the houses_uncommon chest at $CX $CY $CZ"
    read -r HSX HSZ <<<"$HSPOT"
    BELOW=$(ctl block "$HSX" $((CY - 1)) "$HSZ" | jq -r '.block // ""')
    echo "stand cell $HSX $CY $HSZ is $HSPOT_BLOCK below=$BELOW"
    if [ "$BELOW" = "minecraft:air" ]; then
        echo "floor: $(ctl command "setblock $HSX $((CY - 1)) $HSZ minecraft:stone" | jq -r '.chat | join("\n")')"
    fi
    echo "tp: $(ctl command "tp @s $HSX $CY $HSZ" | jq -r '.chat | join("\n")')"
    ctl wait 5 >/dev/null
    echo "player after tp: $(ctl state | jq -c '.player.position')"
    echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
    INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
    echo "interact: $INTERACT"
    echo "$INTERACT" | grep -q '"screen":"container"' \
        || fail "interact with the houses_uncommon chest at $CX $CY $CZ did not open a container (stand cell $HSX $CY $HSZ)"
    ctl wait 10 >/dev/null
    CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
    HSTACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
    HIDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
    HDETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
    echo "container $CX $CY $CZ -> $HSTACKS stack(s); ids: $HIDS; detail: $HDETAIL"
    ctl close >/dev/null 2>&1 || true
    [ "$HSTACKS" -ge 2 ] || fail "the houses_uncommon chest half at $CX $CY $CZ rolled only $HSTACKS stack(s) (threshold >= 2 per half)"
    for id in $HIDS; do
        case " $LT_HU_UNION " in
            *" $id "*) ;;
            *) fail "the houses_uncommon chest half at $CX $CY $CZ rolled $id, which is outside the carried mss:houses_uncommon union" ;;
        esac
    done
    echo "the mss:houses_uncommon chest half at $CX $CY $CZ rolled $HSTACKS stack(s) wholly in the mss:houses_uncommon union (ids: $HIDS; detail: $HDETAIL)"
    if [ "$LT_HU_HALF" = 1 ]; then
        LT_HU1_STACKS=$HSTACKS; LT_HU1_IDS=$HIDS; LT_HU1_DETAIL=$HDETAIL
    else
        LT_HU2_STACKS=$HSTACKS; LT_HU2_IDS=$HIDS; LT_HU2_DETAIL=$HDETAIL
    fi
done

# --------------------------- leg U5: large_tower stash barrel
say "U5. the large_tower mss:stash barrel loot (probe-determined site and stand cell)"
LT_STASH_UNION="minecraft:bread minecraft:cooked_porkchop minecraft:iron_ingot minecraft:gold_ingot minecraft:coal minecraft:arrow minecraft:torch minecraft:emerald minecraft:lapis_lazuli minecraft:ender_pearl minecraft:potion minecraft:diamond minecraft:name_tag minecraft:golden_apple minecraft:book minecraft:enchanted_book minecraft:iron_sword"
read -r CX CY CZ <<<"-13 262 8797"
LT_STASH_BLOCK=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""')
echo "the stash barrel at $CX $CY $CZ reads $LT_STASH_BLOCK"
case "$LT_STASH_BLOCK" in
    minecraft:barrel*) ;;
    *) fail "the probed stash barrel site $CX $CY $CZ reads $LT_STASH_BLOCK, not a barrel" ;;
esac
LT_STASH_SPOT_BLOCK=$(ctl block -12 262 8797 | jq -r '.block // ""')
LT_STASH_BELOW=$(ctl block -12 261 8797 | jq -r '.block // ""')
echo "stand cell -12 262 8797 is $LT_STASH_SPOT_BLOCK below=$LT_STASH_BELOW"
case "$LT_STASH_SPOT_BLOCK" in
    minecraft:air) ;;
    *) fail "the probed stand cell -12 262 8797 reads $LT_STASH_SPOT_BLOCK, not air" ;;
esac
if [ "$LT_STASH_BELOW" = "minecraft:air" ]; then
    echo "floor: $(ctl command "setblock -12 261 8797 minecraft:stone" | jq -r '.chat | join("\n")')"
fi
echo "tp: $(ctl command "tp @s -12 262 8797" | jq -r '.chat | join("\n")')"
ctl wait 5 >/dev/null
echo "player after tp: $(ctl state | jq -c '.player.position')"
echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
echo "interact: $INTERACT"
echo "$INTERACT" | grep -q '"screen":"container"' \
    || fail "interact with the large_tower stash barrel at $CX $CY $CZ did not open a container from the probed stand cell -12 262 8797"
ctl wait 10 >/dev/null
CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
LT_STASH_STACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
LT_STASH_IDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
LT_STASH_DETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
echo "container $CX $CY $CZ -> $LT_STASH_STACKS stack(s); ids: $LT_STASH_IDS; detail: $LT_STASH_DETAIL"
ctl close >/dev/null 2>&1 || true
[ "$LT_STASH_STACKS" -ge 3 ] || fail "the large_tower stash barrel at $CX $CY $CZ rolled only $LT_STASH_STACKS stack(s) (pool0 rolls uniform 3..5, so >= 3)"
for id in $LT_STASH_IDS; do
    case " $LT_STASH_UNION " in
        *" $id "*) ;;
        *) fail "the large_tower stash barrel at $CX $CY $CZ rolled $id, which is outside the carried mss:stash union" ;;
    esac
done
read -r LT_STASHX LT_STASHY LT_STASHZ <<<"$CX $CY $CZ"
echo "the large_tower mss:stash barrel at $LT_STASHX $LT_STASHY $LT_STASHZ rolled $LT_STASH_STACKS stack(s) wholly in the mss:stash union (ids: $LT_STASH_IDS; detail: $LT_STASH_DETAIL)"

# --------------------------- leg U6: large_tower sparse barrel
say "U6. the large_tower mss:sparse barrel loot (probe-determined site and stand cell)"
LT_SPARSE_UNION="minecraft:bread minecraft:apple minecraft:coal minecraft:iron_nugget minecraft:torch minecraft:string minecraft:bone minecraft:flint minecraft:gold_nugget minecraft:iron_ingot minecraft:emerald"
read -r CX CY CZ <<<"-6 261 8799"
LT_SPARSE_BLOCK=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""')
echo "the sparse barrel at $CX $CY $CZ reads $LT_SPARSE_BLOCK"
case "$LT_SPARSE_BLOCK" in
    minecraft:barrel*) ;;
    *) fail "the probed sparse barrel site $CX $CY $CZ reads $LT_SPARSE_BLOCK, not a barrel" ;;
esac
LT_SPARSE_SPOT_BLOCK=$(ctl block -7 261 8799 | jq -r '.block // ""')
LT_SPARSE_BELOW=$(ctl block -7 260 8799 | jq -r '.block // ""')
echo "stand cell -7 261 8799 is $LT_SPARSE_SPOT_BLOCK below=$LT_SPARSE_BELOW"
case "$LT_SPARSE_SPOT_BLOCK" in
    minecraft:air) ;;
    *) fail "the probed stand cell -7 261 8799 reads $LT_SPARSE_SPOT_BLOCK, not air" ;;
esac
if [ "$LT_SPARSE_BELOW" = "minecraft:air" ]; then
    echo "floor: $(ctl command "setblock -7 260 8799 minecraft:stone" | jq -r '.chat | join("\n")')"
fi
echo "tp: $(ctl command "tp @s -7 261 8799" | jq -r '.chat | join("\n")')"
ctl wait 5 >/dev/null
echo "player after tp: $(ctl state | jq -c '.player.position')"
echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
echo "interact: $INTERACT"
echo "$INTERACT" | grep -q '"screen":"container"' \
    || fail "interact with the large_tower sparse barrel at $CX $CY $CZ did not open a container from the probed stand cell -7 261 8799"
ctl wait 10 >/dev/null
CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
LT_SPARSE_STACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
LT_SPARSE_IDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
LT_SPARSE_DETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
echo "container $CX $CY $CZ -> $LT_SPARSE_STACKS stack(s); ids: $LT_SPARSE_IDS; detail: $LT_SPARSE_DETAIL"
ctl close >/dev/null 2>&1 || true
[ "$LT_SPARSE_STACKS" -ge 2 ] || fail "the large_tower sparse barrel at $CX $CY $CZ rolled only $LT_SPARSE_STACKS stack(s) (rolls uniform 2..4, so >= 2)"
for id in $LT_SPARSE_IDS; do
    case " $LT_SPARSE_UNION " in
        *" $id "*) ;;
        *) fail "the large_tower sparse barrel at $CX $CY $CZ rolled $id, which is outside the carried mss:sparse union" ;;
    esac
done
read -r LT_SPARSEX LT_SPARSEY LT_SPARSEZ <<<"$CX $CY $CZ"
echo "the large_tower mss:sparse barrel at $LT_SPARSEX $LT_SPARSEY $LT_SPARSEZ rolled $LT_SPARSE_STACKS stack(s) wholly in the mss:sparse union (ids: $LT_SPARSE_IDS; detail: $LT_SPARSE_DETAIL)"

# --------------------------- leg U7: large_tower junk barrel
say "U7. the large_tower mss:junk barrel loot (probe-determined site and stand cell)"
LT_JUNK_UNION="minecraft:rotten_flesh minecraft:bone minecraft:stick minecraft:gravel minecraft:string minecraft:gunpowder minecraft:coal minecraft:iron_nugget"
read -r CX CY CZ <<<"-7 262 8791"
LT_JUNK_BLOCK=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""')
echo "the junk barrel at $CX $CY $CZ reads $LT_JUNK_BLOCK"
case "$LT_JUNK_BLOCK" in
    minecraft:barrel*) ;;
    *) fail "the probed junk barrel site $CX $CY $CZ reads $LT_JUNK_BLOCK, not a barrel" ;;
esac
LT_JUNK_SPOT_BLOCK=$(ctl block -8 262 8791 | jq -r '.block // ""')
LT_JUNK_BELOW=$(ctl block -8 261 8791 | jq -r '.block // ""')
echo "stand cell -8 262 8791 is $LT_JUNK_SPOT_BLOCK below=$LT_JUNK_BELOW"
case "$LT_JUNK_SPOT_BLOCK" in
    minecraft:air) ;;
    *) fail "the probed stand cell -8 262 8791 reads $LT_JUNK_SPOT_BLOCK, not air" ;;
esac
if [ "$LT_JUNK_BELOW" = "minecraft:air" ]; then
    echo "floor: $(ctl command "setblock -8 261 8791 minecraft:stone" | jq -r '.chat | join("\n")')"
fi
echo "tp: $(ctl command "tp @s -8 262 8791" | jq -r '.chat | join("\n")')"
ctl wait 5 >/dev/null
echo "player after tp: $(ctl state | jq -c '.player.position')"
echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
echo "interact: $INTERACT"
echo "$INTERACT" | grep -q '"screen":"container"' \
    || fail "interact with the large_tower junk barrel at $CX $CY $CZ did not open a container from the probed stand cell -8 262 8791"
ctl wait 10 >/dev/null
CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
LT_JUNK_STACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
LT_JUNK_IDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
LT_JUNK_DETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
echo "container $CX $CY $CZ -> $LT_JUNK_STACKS stack(s); ids: $LT_JUNK_IDS; detail: $LT_JUNK_DETAIL"
ctl close >/dev/null 2>&1 || true
[ "$LT_JUNK_STACKS" -ge 1 ] || fail "the large_tower junk barrel at $CX $CY $CZ rolled only $LT_JUNK_STACKS stack(s) (rolls uniform 1..3, so >= 1)"
for id in $LT_JUNK_IDS; do
    case " $LT_JUNK_UNION " in
        *" $id "*) ;;
        *) fail "the large_tower junk barrel at $CX $CY $CZ rolled $id, which is outside the carried mss:junk union" ;;
    esac
done
read -r LT_JUNKX LT_JUNKY LT_JUNKZ <<<"$CX $CY $CZ"
echo "the large_tower mss:junk barrel at $LT_JUNKX $LT_JUNKY $LT_JUNKZ rolled $LT_JUNK_STACKS stack(s) wholly in the mss:junk union (ids: $LT_JUNK_IDS; detail: $LT_JUNK_DETAIL)"

# ---------------------------------------------------------------- leg X: palm_island
say "X. palm_island: cobblestone at the anchor"
site 0 10000
centre_top 0 10000 palm10000-before
BEFORE_PALM=$(box_count cobblestone 0 10000)
echo "before: cobblestone=$BEFORE_PALM"
[ "$BEFORE_PALM" = 0 ] || fail "cobblestone was already in the palm_island box before the place"
place palm_island 0 10000
echo "$REPLY" | grep -q 'Generated structure "mss:palm_island" at 0, 100, 10000' \
    || fail "the engine did not place mss:palm_island at the anchor: $REPLY"
centre_top 0 10000 palm10000-after
PALM=$(box_count cobblestone 0 10000)
echo "after: cobblestone=$PALM (start template 1_21_5/palm_island carries 64; jungle_wood 18, spruce_stairs 20, dead_bubble_coral_block 16 also 0->exact and moss_block 13 terrain -> 62 in the legs12 probe)"
[ "$PALM" -ge 32 ] || fail "mss:palm_island placed but only $PALM cobblestone blocks are in range (threshold >= 32 of the template's 64)"

# ---------------------------------------------------------------- leg Y: small_pond
say "Y. small_pond: coarse_dirt at the anchor"
site 0 10400
centre_top 0 10400 pond10400-before
BEFORE_POND=$(box_count coarse_dirt 0 10400)
echo "before: coarse_dirt=$BEFORE_POND"
[ "$BEFORE_POND" = 0 ] || fail "coarse_dirt was already in the small_pond box before the place"
place small_pond 0 10400
echo "$REPLY" | grep -q 'Generated structure "mss:small_pond" at 0, 100, 10400' \
    || fail "the engine did not place mss:small_pond at the anchor: $REPLY"
centre_top 0 10400 pond10400-after
POND=$(box_count coarse_dirt 0 10400)
echo "after: coarse_dirt=$POND (start template 1_21_0/small_pond carries 31; large_fern 26, podzol 19, sugar_cane 9, farmland 8, wheat 8 also 0->exact in the legs12 probe)"
[ "$POND" -ge 16 ] || fail "mss:small_pond placed but only $POND coarse_dirt blocks are in range (threshold >= 16 of the template's 31)"

# ---------------------------------------------------------------- leg Z: castle_tower
say "Z. castle_tower: stripped_dark_oak_wood at the anchor"
site 0 10800
centre_top 0 10800 castle10800-before
BEFORE_CASTLE=$(box_count stripped_dark_oak_wood 0 10800)
echo "before: stripped_dark_oak_wood=$BEFORE_CASTLE"
[ "$BEFORE_CASTLE" = 0 ] || fail "stripped_dark_oak_wood was already in the castle_tower box before the place"
place castle_tower 0 10800
echo "$REPLY" | grep -q 'Generated structure "mss:castle_tower" at 0, 100, 10800' \
    || fail "the engine did not place mss:castle_tower at the anchor: $REPLY"
centre_top 0 10800 castle10800-after
CASTLE=$(box_count stripped_dark_oak_wood 0 10800)
echo "after: stripped_dark_oak_wood=$CASTLE (start template 1_21_9/castle_tower carries 176, top piece 0; moss_block 392, stone_brick_stairs 229 = 174+55 top, cobblestone 646 = 643+3 top also 0->exact in the legs13 probe)"
[ "$CASTLE" -ge 88 ] || fail "mss:castle_tower placed but only $CASTLE stripped_dark_oak_wood blocks are in range (threshold >= 88 of the template's 176)"

# ------------------------------------------------- leg Z2: castle_tower_top chest
say "Z2. the castle_tower mss:castle_tower_top single loot (probe-determined site and stand cell)"
CTT_UNION="minecraft:diamond minecraft:iron_ingot minecraft:gold_ingot minecraft:emerald minecraft:golden_apple minecraft:netherite_scrap minecraft:totem_of_undying minecraft:heart_of_the_sea minecraft:saddle minecraft:iron_horse_armor minecraft:golden_horse_armor minecraft:diamond_horse_armor minecraft:trident minecraft:diamond_sword minecraft:diamond_chestplate minecraft:diamond_helmet minecraft:diamond_boots minecraft:iron_sword minecraft:iron_chestplate minecraft:iron_helmet minecraft:iron_leggings minecraft:iron_boots minecraft:iron_pickaxe minecraft:book minecraft:enchanted_book"
read -r CX CY CZ <<<"-2 236 10801"
CTT_BLOCK=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""')
echo "the castle_tower_top single at $CX $CY $CZ reads $CTT_BLOCK"
case "$CTT_BLOCK" in
    minecraft:chest*) ;;
    *) fail "the probed castle_tower_top single site $CX $CY $CZ reads $CTT_BLOCK, not a chest" ;;
esac
CTT_SPOT_BLOCK=$(ctl block -3 236 10801 | jq -r '.block // ""')
CTT_BELOW=$(ctl block -3 235 10801 | jq -r '.block // ""')
echo "stand cell -3 236 10801 is $CTT_SPOT_BLOCK below=$CTT_BELOW"
case "$CTT_SPOT_BLOCK" in
    minecraft:air) ;;
    *) fail "the probed stand cell -3 236 10801 reads $CTT_SPOT_BLOCK, not air" ;;
esac
if [ "$CTT_BELOW" = "minecraft:air" ]; then
    echo "floor: $(ctl command "setblock -3 235 10801 minecraft:stone" | jq -r '.chat | join("\n")')"
fi
echo "tp: $(ctl command "tp @s -3 236 10801" | jq -r '.chat | join("\n")')"
ctl wait 5 >/dev/null
echo "player after tp: $(ctl state | jq -c '.player.position')"
echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
echo "interact: $INTERACT"
echo "$INTERACT" | grep -q '"screen":"container"' \
    || fail "interact with the castle_tower_top single at $CX $CY $CZ did not open a container from the probed stand cell -3 236 10801"
ctl wait 10 >/dev/null
CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
CTT_STACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
CTT_IDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
CTT_DETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
echo "container $CX $CY $CZ -> $CTT_STACKS stack(s); ids: $CTT_IDS; detail: $CTT_DETAIL"
ctl close >/dev/null 2>&1 || true
[ "$CTT_STACKS" -ge 3 ] || fail "the castle_tower_top single at $CX $CY $CZ rolled only $CTT_STACKS stack(s) (rolls uniform 3..6, so >= 3)"
for id in $CTT_IDS; do
    case " $CTT_UNION " in
        *" $id "*) ;;
        *) fail "the castle_tower_top single at $CX $CY $CZ rolled $id, which is outside the carried mss:castle_tower_top union" ;;
    esac
done
read -r CTTX CTTY CTTZ <<<"$CX $CY $CZ"
echo "the castle_tower_top single at $CTTX $CTTY $CTTZ rolled $CTT_STACKS stack(s) wholly in the mss:castle_tower_top union (ids: $CTT_IDS; detail: $CTT_DETAIL)"

# ---------------------------------------------------------------- leg AA: small_tower
say "AA. small_tower: oak_wood at the anchor"
site 0 11200
centre_top 0 11200 smalltower11200-before
BEFORE_SMALLTOWER=$(box_count oak_wood 0 11200)
echo "before: oak_wood=$BEFORE_SMALLTOWER"
[ "$BEFORE_SMALLTOWER" = 0 ] || fail "oak_wood was already in the small_tower box before the place"
place small_tower 0 11200
echo "$REPLY" | grep -q 'Generated structure "mss:small_tower" at 0, 100, 11200' \
    || fail "the engine did not place mss:small_tower at the anchor: $REPLY"
centre_top 0 11200 smalltower11200-after
SMALLTOWER=$(box_count oak_wood 0 11200)
echo "after: oak_wood=$SMALLTOWER (start template 1_21_0/small_tower carries 48; moss_block 74, mossy_cobblestone 47, stone_bricks 36 also 0->exact in the legs13 probe)"
[ "$SMALLTOWER" -ge 24 ] || fail "mss:small_tower placed but only $SMALLTOWER oak_wood blocks are in range (threshold >= 24 of the template's 48)"

# ------------------------------------------------- leg AB: small_tower houses_rare chest
say "AB. the small_tower mss:houses_rare single loot (probe-determined site and stand cell)"
ST_HR_UNION="minecraft:candle minecraft:lantern minecraft:clock minecraft:compass minecraft:name_tag minecraft:gold_nugget minecraft:string minecraft:iron_ingot minecraft:gold_ingot minecraft:diamond minecraft:lapis_lazuli minecraft:redstone minecraft:redstone_block minecraft:book minecraft:enchanted_book minecraft:golden_apple minecraft:experience_bottle minecraft:diamond_sword minecraft:saddle minecraft:enchanted_golden_apple"
ST_HR_ONLY="minecraft:candle minecraft:lantern minecraft:clock minecraft:compass minecraft:name_tag minecraft:redstone minecraft:redstone_block minecraft:experience_bottle minecraft:enchanted_golden_apple"
read -r CX CY CZ <<<"-10 169 11201"
ST_BLOCK=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""')
echo "the houses_rare single at $CX $CY $CZ reads $ST_BLOCK"
case "$ST_BLOCK" in
    minecraft:chest*) ;;
    *) fail "the probed houses_rare single site $CX $CY $CZ reads $ST_BLOCK, not a chest" ;;
esac
ST_SPOT_BLOCK=$(ctl block -9 169 11201 | jq -r '.block // ""')
ST_BELOW=$(ctl block -9 168 11201 | jq -r '.block // ""')
echo "stand cell -9 169 11201 is $ST_SPOT_BLOCK below=$ST_BELOW"
case "$ST_SPOT_BLOCK" in
    minecraft:air|minecraft:moss_carpet|minecraft:short_grass|minecraft:tall_grass|minecraft:snow) ;;
    *) fail "the probed stand cell -9 169 11201 reads $ST_SPOT_BLOCK, not a passable cell" ;;
esac
if [ "$ST_BELOW" = "minecraft:air" ]; then
    echo "floor: $(ctl command "setblock -9 168 11201 minecraft:stone" | jq -r '.chat | join("\n")')"
fi
echo "tp: $(ctl command "tp @s -9 169 11201" | jq -r '.chat | join("\n")')"
ctl wait 5 >/dev/null
echo "player after tp: $(ctl state | jq -c '.player.position')"
echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
echo "interact: $INTERACT"
echo "$INTERACT" | grep -q '"screen":"container"' \
    || fail "interact with the small_tower houses_rare single at $CX $CY $CZ did not open a container from the probed stand cell -9 169 11201"
ctl wait 10 >/dev/null
CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
ST_HR_STACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
ST_HR_IDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
ST_HR_DETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
echo "container $CX $CY $CZ -> $ST_HR_STACKS stack(s); ids: $ST_HR_IDS; detail: $ST_HR_DETAIL"
ctl close >/dev/null 2>&1 || true
[ "$ST_HR_STACKS" -ge 6 ] || fail "the small_tower houses_rare single at $CX $CY $CZ rolled only $ST_HR_STACKS stack(s) (pools roll 2..4 + 4..7 with no empty entry, so >= 6)"
for id in $ST_HR_IDS; do
    case " $ST_HR_UNION " in
        *" $id "*) ;;
        *) fail "the small_tower houses_rare single at $CX $CY $CZ rolled $id, which is outside the carried mss:houses_rare union" ;;
    esac
done
ST_HR_DISTINCTIVE=""
for id in $ST_HR_IDS; do
    case " $ST_HR_ONLY " in *" $id "*) ST_HR_DISTINCTIVE=1 ;; esac
done
if [ -z "$ST_HR_DISTINCTIVE" ]; then
    echo "the chest at $CX $CY $CZ rolled no houses_rare-only id (overlap-only roll); the chest is still identified as the template [26,37,17] houses_rare single by the legs13 probe mapping"
else
    echo "the chest at $CX $CY $CZ rolled a houses_rare-only id as well"
fi
read -r STHRX STHRY STHRZ <<<"$CX $CY $CZ"
echo "the small_tower mss:houses_rare single at $STHRX $STHRY $STHRZ rolled $ST_HR_STACKS stack(s) wholly in the mss:houses_rare union (ids: $ST_HR_IDS; detail: $ST_HR_DETAIL)"

# ---------------------------------------------------------------- leg AC: castle_ruin
say "AC. castle_ruin: stone_bricks at the anchor"
site 0 11600
centre_top 0 11600 castle11600-before
BEFORE_CASTLE_RUIN=$(box_count stone_bricks 0 11600)
echo "before: stone_bricks=$BEFORE_CASTLE_RUIN"
[ "$BEFORE_CASTLE_RUIN" = 0 ] || fail "stone_bricks was already in the castle_ruin box before the place"
place castle_ruin 0 11600
echo "$REPLY" | grep -q 'Generated structure "mss:castle_ruin" at 0, 100, 11600' \
    || fail "the engine did not place mss:castle_ruin at the anchor: $REPLY"
centre_top 0 11600 castle11600-after
CASTLE_RUIN=$(box_count stone_bricks 0 11600)
echo "after: stone_bricks=$CASTLE_RUIN (start template 1_21_0/castle_ruin carries 94; stone_brick_wall 45, cobblestone_stairs 30, cracked_stone_bricks 15, mossy_cobblestone 15, spruce_trapdoor 20, tuff 432 also 0->exact in the legs14 probe)"
[ "$CASTLE_RUIN" -ge 47 ] || fail "mss:castle_ruin placed but only $CASTLE_RUIN stone_bricks blocks are in range (threshold >= 47 of the template's 94)"

# ------------------------------------------------- leg AE: castle_ruin crystal chest
say "AE. the castle_ruin mss:crystal single loot (probe-determined site and stand cell)"
CR_UNION="minecraft:iron_ingot minecraft:gold_ingot minecraft:emerald minecraft:diamond minecraft:amethyst_shard minecraft:amethyst_block minecraft:tinted_glass minecraft:experience_bottle minecraft:spyglass minecraft:iron_nugget minecraft:gold_nugget minecraft:lapis_lazuli minecraft:echo_shard"
CR_ONLY="minecraft:amethyst_shard minecraft:amethyst_block minecraft:tinted_glass minecraft:experience_bottle minecraft:spyglass minecraft:lapis_lazuli minecraft:echo_shard"
read -r CX CY CZ <<<"-6 227 11603"
CR_BLOCK=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""')
echo "the crystal single at $CX $CY $CZ reads $CR_BLOCK"
case "$CR_BLOCK" in
    minecraft:chest*) ;;
    *) fail "the probed crystal single site $CX $CY $CZ reads $CR_BLOCK, not a chest" ;;
esac
CR_SPOT_BLOCK=$(ctl block -5 227 11603 | jq -r '.block // ""')
CR_BELOW=$(ctl block -5 226 11603 | jq -r '.block // ""')
echo "stand cell -5 227 11603 is $CR_SPOT_BLOCK below=$CR_BELOW"
case "$CR_SPOT_BLOCK" in
    minecraft:air|minecraft:moss_carpet|minecraft:short_grass|minecraft:tall_grass|minecraft:snow) ;;
    *) fail "the probed stand cell -5 227 11603 reads $CR_SPOT_BLOCK, not a passable cell" ;;
esac
if [ "$CR_BELOW" = "minecraft:air" ]; then
    echo "floor: $(ctl command "setblock -5 226 11603 minecraft:stone" | jq -r '.chat | join("\n")')"
fi
echo "tp: $(ctl command "tp @s -5 227 11603" | jq -r '.chat | join("\n")')"
ctl wait 5 >/dev/null
echo "player after tp: $(ctl state | jq -c '.player.position')"
echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
echo "interact: $INTERACT"
echo "$INTERACT" | grep -q '"screen":"container"' \
    || fail "interact with the castle_ruin crystal single at $CX $CY $CZ did not open a container from the probed stand cell -5 227 11603"
ctl wait 10 >/dev/null
CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
CR_STACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
CR_IDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
CR_DETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
echo "container $CX $CY $CZ -> $CR_STACKS stack(s); ids: $CR_IDS; detail: $CR_DETAIL"
ctl close >/dev/null 2>&1 || true
[ "$CR_STACKS" -ge 4 ] || fail "the castle_ruin crystal single at $CX $CY $CZ rolled only $CR_STACKS stack(s) (pools roll 3..5 + 1..2 with no empty entry, so >= 4)"
for id in $CR_IDS; do
    case " $CR_UNION " in
        *" $id "*) ;;
        *) fail "the castle_ruin crystal single at $CX $CY $CZ rolled $id, which is outside the carried mss:crystal union" ;;
    esac
done
CR_DISTINCTIVE=""
for id in $CR_IDS; do
    case " $CR_ONLY " in *" $id "*) CR_DISTINCTIVE=1 ;; esac
done
if [ -z "$CR_DISTINCTIVE" ]; then
    echo "the chest at $CX $CY $CZ rolled no crystal-only id (overlap-only roll); the chest is still identified as a template crystal single by the legs14 probe mapping"
else
    echo "the chest at $CX $CY $CZ rolled a crystal-only id as well"
fi
read -r CRX CRY CRZ <<<"$CX $CY $CZ"
echo "the castle_ruin mss:crystal single at $CRX $CRY $CRZ rolled $CR_STACKS stack(s) wholly in the mss:crystal union (ids: $CR_IDS; detail: $CR_DETAIL)"

# ---------------------------------------------------------------- leg AD: birch_river
say "AD. birch_river: birch_wood at the anchor"
site 0 12000
centre_top 0 12000 birch12000-before
BEFORE_BIRCH=$(box_count birch_wood 0 12000)
echo "before: birch_wood=$BEFORE_BIRCH"
[ "$BEFORE_BIRCH" = 0 ] || fail "birch_wood was already in the birch_river box before the place"
place birch_river 0 12000
echo "$REPLY" | grep -q 'Generated structure "mss:birch_river" at 0, 100, 12000' \
    || fail "the engine did not place mss:birch_river at the anchor: $REPLY"
centre_top 0 12000 birch12000-after
BIRCH=$(box_count birch_wood 0 12000)
echo "after: birch_wood=$BIRCH (start template 1_21_0/birch_river carries 122; birch_fence 46, birch_log 26, cobblestone 534, moss_block 459, coarse_dirt 320, dead_bubble_coral_block 107, birch_leaves 909 also 0->exact in the legs14 probe)"
[ "$BIRCH" -ge 61 ] || fail "mss:birch_river placed but only $BIRCH birch_wood blocks are in range (threshold >= 61 of the template's 122)"

# ---------------------------------------------------------------- leg AF: cherry_river
say "AF. cherry_river: cherry_wood at the anchor"
site 0 12400
far_site 0 12400
centre_top 0 12400 cherry12400-before
BEFORE_CHERRY=$(box_count cherry_wood 0 12400)
echo "before: cherry_wood=$BEFORE_CHERRY"
[ "$BEFORE_CHERRY" = 0 ] || fail "cherry_wood was already in the cherry_river box before the place"
place cherry_river 0 12400
echo "$REPLY" | grep -q 'Generated structure "mss:cherry_river" at 0, 100, 12400' \
    || fail "the engine did not place mss:cherry_river at the anchor: $REPLY"
ctl wait 120 >/dev/null
centre_top 0 12400 cherry12400-after
CHERRY=$(box_count cherry_wood 0 12400)
echo "after: cherry_wood=$CHERRY (start template 1_21_0/cherry_river carries 86; cherry_log 7, moss_block 992, cobblestone 456, cherry_leaves 416, dead_bubble_coral_block 53, nether_brick_fence 14, bamboo 136 also 0->exact in the legs15 probes)"
[ "$CHERRY" -ge 43 ] || fail "mss:cherry_river placed but only $CHERRY cherry_wood blocks are in range (threshold >= 43 of the template's 86)"

# ---------------------------------------------------------------- leg AG: frozen_pond
say "AG. frozen_pond: snow_block at the anchor"
site 0 12800
far_site 0 12800
centre_top 0 12800 frozen12800-before
BEFORE_FROZEN=$(box_count snow_block 0 12800)
echo "before: snow_block=$BEFORE_FROZEN"
[ "$BEFORE_FROZEN" = 0 ] || fail "snow_block was already in the frozen_pond box before the place"
place frozen_pond 0 12800
echo "$REPLY" | grep -q 'Generated structure "mss:frozen_pond" at 0, 100, 12800' \
    || fail "the engine did not place mss:frozen_pond at the anchor: $REPLY"
ctl wait 120 >/dev/null
centre_top 0 12800 frozen12800-after
FROZEN=$(box_count snow_block 0 12800)
echo "after: snow_block=$FROZEN (start template 1_21_0/frozen_pond carries 1098; ice 65, spruce_wood 28, cyan_terracotta 10, mossy_cobblestone 22, cobblestone_wall 61, cobblestone 756 also 0->exact in the legs15 probes)"
[ "$FROZEN" -ge 549 ] || fail "mss:frozen_pond placed but only $FROZEN snow_block blocks are in range (threshold >= 549 of the template's 1098)"

# ---------------------------------------------------------------- leg AH: nether_portal
say "AH. nether_portal: netherrack at the anchor"
site 0 13200
far_site 0 13200
centre_top 0 13200 nether13200-before
BEFORE_NETHER=$(box_count netherrack 0 13200)
echo "before: netherrack=$BEFORE_NETHER"
[ "$BEFORE_NETHER" = 0 ] || fail "netherrack was already in the nether_portal box before the place"
place nether_portal 0 13200
echo "$REPLY" | grep -q 'Generated structure "mss:nether_portal" at 0, 100, 13200' \
    || fail "the engine did not place mss:nether_portal at the anchor: $REPLY"
ctl wait 120 >/dev/null
centre_top 0 13200 nether13200-after
NETHERP=$(box_count netherrack 0 13200)
echo "after: netherrack=$NETHERP (start template 1_21_0/nether_portal carries 244; warped_wart_block 51, nether_wart_block 30, obsidian 10, lava 8, warped_stem 11, moss_block 627, cobblestone 306, spawner 4 also 0->exact in the legs15 probe)"
[ "$NETHERP" -ge 122 ] || fail "mss:nether_portal placed but only $NETHERP netherrack blocks are in range (threshold >= 122 of the template's 244)"

# ------------------------------------------------- leg AI: nether_portal houses_common chest
say "AI. the nether_portal mss:houses_common single loot (probe-determined site and stand cell)"
NPHC_UNION="minecraft:gold_nugget minecraft:potato minecraft:bread minecraft:apple minecraft:book minecraft:stick minecraft:emerald minecraft:oak_sapling"
NPHC_ONLY="minecraft:potato minecraft:book minecraft:stick minecraft:oak_sapling"
read -r CX CY CZ <<<"4 174 13188"
NPHC_BLOCK=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""')
echo "the houses_common single at $CX $CY $CZ reads $NPHC_BLOCK"
case "$NPHC_BLOCK" in
    minecraft:chest*) ;;
    *) fail "the probed houses_common single site $CX $CY $CZ reads $NPHC_BLOCK, not a chest" ;;
esac
NPHC_SPOT_BLOCK=$(ctl block 3 174 13188 | jq -r '.block // ""')
NPHC_BELOW=$(ctl block 3 173 13188 | jq -r '.block // ""')
echo "stand cell 3 174 13188 is $NPHC_SPOT_BLOCK below=$NPHC_BELOW"
case "$NPHC_SPOT_BLOCK" in
    minecraft:air|minecraft:moss_carpet|minecraft:short_grass|minecraft:tall_grass|minecraft:snow) ;;
    *) fail "the probed stand cell 3 174 13188 reads $NPHC_SPOT_BLOCK, not a passable cell" ;;
esac
if [ "$NPHC_BELOW" = "minecraft:air" ]; then
    echo "floor: $(ctl command "setblock 3 173 13188 minecraft:stone" | jq -r '.chat | join("\n")')"
fi
echo "tp: $(ctl command "tp @s 3 174 13188" | jq -r '.chat | join("\n")')"
ctl wait 5 >/dev/null
echo "player after tp: $(ctl state | jq -c '.player.position')"
echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
echo "interact: $INTERACT"
echo "$INTERACT" | grep -q '"screen":"container"' \
    || fail "interact with the nether_portal houses_common single at $CX $CY $CZ did not open a container from the probed stand cell 3 174 13188"
ctl wait 10 >/dev/null
CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
NPHC_STACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
NPHC_IDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
NPHC_DETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
echo "container $CX $CY $CZ -> $NPHC_STACKS stack(s); ids: $NPHC_IDS; detail: $NPHC_DETAIL"
ctl close >/dev/null 2>&1 || true
[ "$NPHC_STACKS" -ge 2 ] || fail "the nether_portal houses_common single at $CX $CY $CZ rolled only $NPHC_STACKS stack(s) (rolls uniform 2..4 with no empty entry, so >= 2)"
for id in $NPHC_IDS; do
    case " $NPHC_UNION " in
        *" $id "*) ;;
        *) fail "the nether_portal houses_common single at $CX $CY $CZ rolled $id, which is outside the carried mss:houses_common union" ;;
    esac
done
NPHC_DISTINCTIVE=""
for id in $NPHC_IDS; do
    case " $NPHC_ONLY " in *" $id "*) NPHC_DISTINCTIVE=1 ;; esac
done
if [ -z "$NPHC_DISTINCTIVE" ]; then
    echo "the chest at $CX $CY $CZ rolled no houses_common-only id (overlap-only roll); the chest is still identified as the template [29,17,16] houses_common single by the legs15 probe mapping"
else
    echo "the chest at $CX $CY $CZ rolled a houses_common-only id as well"
fi
read -r NPHCX NPHCY NPHCZ <<<"$CX $CY $CZ"
echo "the nether_portal mss:houses_common single at $NPHCX $NPHCY $NPHCZ rolled $NPHC_STACKS stack(s) wholly in the mss:houses_common union (ids: $NPHC_IDS; detail: $NPHC_DETAIL)"

# ---------------------------------------------------------------- leg AJ: leaf_hollow
say "AJ. leaf_hollow: oak_wood and moss_block at the anchor"
site 0 13600
far_site 0 13600
centre_top 0 13600 leaf13600-before
BEFORE_LEAF=$(wide_count oak_wood 0 13600 96)
BEFORE_LEAFMOSS=$(wide_count moss_block 0 13600 96)
echo "before: oak_wood=$BEFORE_LEAF moss_block=$BEFORE_LEAFMOSS"
[ "$BEFORE_LEAF" = 0 ] && [ "$BEFORE_LEAFMOSS" = 0 ] || fail "a leaf_hollow signature was already in the volume before the place"
place leaf_hollow 0 13600
echo "$REPLY" | grep -q 'Generated structure "mss:leaf_hollow" at 0, 100, 13600' \
    || fail "the engine did not place mss:leaf_hollow at the anchor: $REPLY"
ctl wait 120 >/dev/null
centre_top 0 13600 leaf13600-after
LEAF=$(wide_count oak_wood 0 13600 96)
LEAFMOSS=$(wide_count moss_block 0 13600 96)
echo "after: oak_wood=$LEAF moss_block=$LEAFMOSS (start template 1_21_5/leaf_hollow carries 30 and 503; sides 29+64 and 108+60+73; the legs16 probe measured exactly 123 and 744 over the full volume)"
[ "$LEAF" -ge 15 ] || fail "mss:leaf_hollow placed but only $LEAF oak_wood blocks are in range (threshold >= 15 of the start template's 30)"
[ "$LEAFMOSS" -ge 252 ] || fail "mss:leaf_hollow placed but only $LEAFMOSS moss_block blocks are in range (threshold >= 252 of the start template's 503)"

# ------------------------------------------------- leg AK: leaf_hollow houses_uncommon chest
say "AK. the leaf_hollow mss:houses_uncommon single loot (probe-determined site and stand cell)"
LFHU_UNION="minecraft:charcoal minecraft:coal minecraft:iron_ingot minecraft:gold_nugget minecraft:bread minecraft:cooked_chicken minecraft:flint_and_steel minecraft:emerald minecraft:clock minecraft:compass minecraft:leather_chestplate minecraft:golden_apple minecraft:book minecraft:enchanted_book minecraft:potion minecraft:iron_sword minecraft:ender_pearl minecraft:diamond"
LFHU_ONLY="minecraft:charcoal minecraft:cooked_chicken minecraft:flint_and_steel minecraft:clock minecraft:compass minecraft:leather_chestplate minecraft:potion minecraft:iron_sword minecraft:ender_pearl"
read -r CX CY CZ <<<"18 152 13585"
LFHU_BLOCK=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""')
echo "the houses_uncommon single at $CX $CY $CZ reads $LFHU_BLOCK"
case "$LFHU_BLOCK" in
    minecraft:chest*) ;;
    *) fail "the probed houses_uncommon single site $CX $CY $CZ reads $LFHU_BLOCK, not a chest" ;;
esac
LFHU_SPOT_BLOCK=$(ctl block 19 152 13585 | jq -r '.block // ""')
LFHU_BELOW=$(ctl block 19 151 13585 | jq -r '.block // ""')
echo "stand cell 19 152 13585 is $LFHU_SPOT_BLOCK below=$LFHU_BELOW"
case "$LFHU_SPOT_BLOCK" in
    minecraft:air|minecraft:moss_carpet|minecraft:short_grass|minecraft:tall_grass|minecraft:snow) ;;
    *) fail "the probed stand cell 19 152 13585 reads $LFHU_SPOT_BLOCK, not a passable cell" ;;
esac
if [ "$LFHU_BELOW" = "minecraft:air" ]; then
    echo "floor: $(ctl command "setblock 19 151 13585 minecraft:stone" | jq -r '.chat | join("\n")')"
fi
echo "tp: $(ctl command "tp @s 19 152 13585" | jq -r '.chat | join("\n")')"
ctl wait 5 >/dev/null
echo "player after tp: $(ctl state | jq -c '.player.position')"
echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
echo "interact: $INTERACT"
echo "$INTERACT" | grep -q '"screen":"container"' \
    || fail "interact with the leaf_hollow houses_uncommon single at $CX $CY $CZ did not open a container from the probed stand cell 19 152 13585"
ctl wait 10 >/dev/null
CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
LFHU_STACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
LFHU_IDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
LFHU_DETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
echo "container $CX $CY $CZ -> $LFHU_STACKS stack(s); ids: $LFHU_IDS; detail: $LFHU_DETAIL"
ctl close >/dev/null 2>&1 || true
[ "$LFHU_STACKS" -ge 2 ] || fail "the leaf_hollow houses_uncommon single at $CX $CY $CZ rolled only $LFHU_STACKS stack(s) (pool1 rolls uniform 2..5 with no empty entry, so >= 2)"
for id in $LFHU_IDS; do
    case " $LFHU_UNION " in
        *" $id "*) ;;
        *) fail "the leaf_hollow houses_uncommon single at $CX $CY $CZ rolled $id, which is outside the carried mss:houses_uncommon union" ;;
    esac
done
LFHU_DISTINCTIVE=""
for id in $LFHU_IDS; do
    case " $LFHU_ONLY " in *" $id "*) LFHU_DISTINCTIVE=1 ;; esac
done
if [ -z "$LFHU_DISTINCTIVE" ]; then
    echo "the chest at $CX $CY $CZ rolled no houses_uncommon-only id (overlap-only roll); the chest is still identified as the template [38,12,42] houses_uncommon single by the legs16 probe mapping"
else
    echo "the chest at $CX $CY $CZ rolled a houses_uncommon-only id as well"
fi
read -r LFHUX LFHUY LFHUZ <<<"$CX $CY $CZ"
echo "the leaf_hollow mss:houses_uncommon single at $LFHUX $LFHUY $LFHUZ rolled $LFHU_STACKS stack(s) wholly in the mss:houses_uncommon union (ids: $LFHU_IDS; detail: $LFHU_DETAIL)"

# ---------------------------------------------------------------- leg AL: spruce_huts
say "AL. spruce_huts: snow_block at the anchor"
site 0 14000
far_site 0 14000
centre_top 0 14000 spruce14000-before
BEFORE_SPRUCE=$(box_count snow_block 0 14000)
echo "before: snow_block=$BEFORE_SPRUCE"
[ "$BEFORE_SPRUCE" = 0 ] || fail "snow_block was already in the spruce_huts box before the place"
place spruce_huts 0 14000
echo "$REPLY" | grep -q 'Generated structure "mss:spruce_huts" at 0, 100, 14000' \
    || fail "the engine did not place mss:spruce_huts at the anchor: $REPLY"
ctl wait 120 >/dev/null
centre_top 0 14000 spruce14000-after
SPRUCE=$(box_count snow_block 0 14000)
echo "after: snow_block=$SPRUCE (start template 1_21_5/spruce_huts carries 1556; spruce_stairs 154, cobblestone 371, packed_ice 19 also 0->exact in the legs16 probe)"
[ "$SPRUCE" -ge 778 ] || fail "mss:spruce_huts placed but only $SPRUCE snow_block blocks are in range (threshold >= 778 of the template's 1556)"

# ------------------------------------------------- leg AM: spruce_huts general barrel
say "AM. the spruce_huts mss:general barrel loot (probe-determined site and stand cell)"
SPG_UNION="minecraft:iron_ingot minecraft:iron_nugget minecraft:emerald minecraft:gold_nugget minecraft:bread minecraft:apple minecraft:coal minecraft:torch minecraft:string minecraft:arrow minecraft:gold_ingot minecraft:book minecraft:enchanted_book minecraft:golden_apple minecraft:diamond"
read -r CX CY CZ <<<"-12 225 14006"
SPG_BLOCK=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""')
echo "the general barrel at $CX $CY $CZ reads $SPG_BLOCK"
case "$SPG_BLOCK" in
    minecraft:barrel*) ;;
    *) fail "the probed general barrel site $CX $CY $CZ reads $SPG_BLOCK, not a barrel" ;;
esac
SPG_SPOT_BLOCK=$(ctl block -11 225 14006 | jq -r '.block // ""')
SPG_BELOW=$(ctl block -11 224 14006 | jq -r '.block // ""')
echo "stand cell -11 225 14006 is $SPG_SPOT_BLOCK below=$SPG_BELOW"
case "$SPG_SPOT_BLOCK" in
    minecraft:air|minecraft:moss_carpet|minecraft:short_grass|minecraft:tall_grass|minecraft:snow) ;;
    *) fail "the probed stand cell -11 225 14006 reads $SPG_SPOT_BLOCK, not a passable cell" ;;
esac
if [ "$SPG_BELOW" = "minecraft:air" ]; then
    echo "floor: $(ctl command "setblock -11 224 14006 minecraft:stone" | jq -r '.chat | join("\n")')"
fi
echo "tp: $(ctl command "tp @s -11 225 14006" | jq -r '.chat | join("\n")')"
ctl wait 5 >/dev/null
echo "player after tp: $(ctl state | jq -c '.player.position')"
echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
echo "interact: $INTERACT"
echo "$INTERACT" | grep -q '"screen":"container"' \
    || fail "interact with the spruce_huts general barrel at $CX $CY $CZ did not open a container from the probed stand cell -11 225 14006"
ctl wait 10 >/dev/null
CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
SPG_STACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
SPG_IDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
SPG_DETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
echo "container $CX $CY $CZ -> $SPG_STACKS stack(s); ids: $SPG_IDS; detail: $SPG_DETAIL"
ctl close >/dev/null 2>&1 || true
[ "$SPG_STACKS" -ge 3 ] || fail "the spruce_huts general barrel at $CX $CY $CZ rolled only $SPG_STACKS stack(s) (pool1 rolls uniform 1..3 + pool2 uniform 2..4 with no empty entry in either, so >= 3)"
for id in $SPG_IDS; do
    case " $SPG_UNION " in
        *" $id "*) ;;
        *) fail "the spruce_huts general barrel at $CX $CY $CZ rolled $id, which is outside the carried mss:general union" ;;
    esac
done
read -r SPGX SPGY SPGZ <<<"$CX $CY $CZ"
echo "the spruce_huts mss:general barrel at $SPGX $SPGY $SPGZ rolled $SPG_STACKS stack(s) wholly in the mss:general union (ids: $SPG_IDS; detail: $SPG_DETAIL)"

# ---------------------------------------------------------------- leg AN: taiga
say "AN. taiga: packed_ice and spruce_log at the anchor (polled readback)"
site 0 14400
far_site 0 14400
centre_top 0 14400 taiga14400-before
BEFORE_PACKED=$(box_count packed_ice 0 14400)
BEFORE_TLOG=$(box_count spruce_log 0 14400)
echo "before: packed_ice=$BEFORE_PACKED spruce_log=$BEFORE_TLOG"
[ "$BEFORE_PACKED" = 0 ] || fail "packed_ice was already in the taiga box before the place"
place taiga 0 14400
echo "$REPLY" | grep -q 'Generated structure "mss:taiga" at 0, 100, 14400' \
    || fail "the engine did not place mss:taiga at the anchor: $REPLY"
ctl wait 120 >/dev/null
centre_top 0 14400 taiga14400-after
PACKED=0
for i in $(seq 1 30); do
    PACKED=$(box_count packed_ice 0 14400)
    echo "polled readback $i: packed_ice=$PACKED"
    [ "$PACKED" -ge 51 ] && break
    ctl wait 20 >/dev/null
done
echo "after (polled): packed_ice=$PACKED (start template 1_21_9/taiga carries 101, taiga_top 0; the legs17 probe measured exactly 101 over +-96)"
[ "$PACKED" -ge 51 ] || fail "mss:taiga placed but only $PACKED packed_ice blocks are in range after polling (threshold >= 51 of the template's 101)"
TLOG=$(box_count spruce_log 0 14400)
echo "after: spruce_log=$TLOG (start template carries 152; before=$BEFORE_TLOG in the 64-box, 67 terrain over +-96 in the legs17 probe)"
[ "$TLOG" -ge 76 ] || fail "mss:taiga placed but only $TLOG spruce_log blocks are in the 64-box (threshold >= 76 of the template's 152)"
echo "tp: $(ctl command "tp @s 0 225 14400" | jq -r '.chat | join("\n")')"
ctl wait 5 >/dev/null
FB_PACKED=$(ctl find-block packed_ice 48 | jq -r '.count')
echo "find-block packed_ice 48 from inside the placed template: count=$FB_PACKED"
[ "$FB_PACKED" -ge 51 ] || fail "find-block packed_ice 48 from inside the placed taiga read only $FB_PACKED (threshold >= 51 of the template's 101)"

# ------------------------------------------------- leg AO: taiga abandoned chest
say "AO. the taiga mss:abandoned single loot (probe-determined site and stand cell)"
TGAB_UNION="minecraft:rotten_flesh minecraft:bone minecraft:string minecraft:arrow minecraft:gunpowder minecraft:spider_eye minecraft:iron_nugget minecraft:gold_nugget minecraft:iron_ingot minecraft:emerald minecraft:iron_sword"
TGAB_ONLY="minecraft:rotten_flesh minecraft:bone minecraft:gunpowder minecraft:spider_eye"
read -r CX CY CZ <<<"4 225 14409"
TGAB_BLOCK=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""')
echo "the abandoned single at $CX $CY $CZ reads $TGAB_BLOCK"
case "$TGAB_BLOCK" in
    minecraft:chest*) ;;
    *) fail "the probed abandoned single site $CX $CY $CZ reads $TGAB_BLOCK, not a chest" ;;
esac
TGAB_SPOT_BLOCK=$(ctl block 5 225 14409 | jq -r '.block // ""')
TGAB_BELOW=$(ctl block 5 224 14409 | jq -r '.block // ""')
echo "stand cell 5 225 14409 is $TGAB_SPOT_BLOCK below=$TGAB_BELOW"
case "$TGAB_SPOT_BLOCK" in
    minecraft:air|minecraft:moss_carpet|minecraft:short_grass|minecraft:tall_grass|minecraft:snow) ;;
    *) fail "the probed stand cell 5 225 14409 reads $TGAB_SPOT_BLOCK, not a passable cell" ;;
esac
if [ "$TGAB_BELOW" = "minecraft:air" ]; then
    echo "floor: $(ctl command "setblock 5 224 14409 minecraft:stone" | jq -r '.chat | join("\n")')"
fi
echo "tp: $(ctl command "tp @s 5 225 14409" | jq -r '.chat | join("\n")')"
ctl wait 5 >/dev/null
echo "player after tp: $(ctl state | jq -c '.player.position')"
echo "look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
INTERACT=$(ctl interact "$CX" "$CY" "$CZ")
echo "interact: $INTERACT"
echo "$INTERACT" | grep -q '"screen":"container"' \
    || fail "interact with the taiga abandoned single at $CX $CY $CZ did not open a container from the probed stand cell 5 225 14409"
ctl wait 10 >/dev/null
CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
TGAB_STACKS=$(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')
TGAB_IDS=$(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')
TGAB_DETAIL=$(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')
echo "container $CX $CY $CZ -> $TGAB_STACKS stack(s); ids: $TGAB_IDS; detail: $TGAB_DETAIL"
ctl close >/dev/null 2>&1 || true
[ "$TGAB_STACKS" -ge 3 ] || fail "the taiga abandoned single at $CX $CY $CZ rolled only $TGAB_STACKS stack(s) (pool1 rolls uniform 2..5 + pool2 rolls 1 with no empty entry in either, so >= 3)"
for id in $TGAB_IDS; do
    case " $TGAB_UNION " in
        *" $id "*) ;;
        *) fail "the taiga abandoned single at $CX $CY $CZ rolled $id, which is outside the carried mss:abandoned union" ;;
    esac
done
TGAB_DISTINCTIVE=""
for id in $TGAB_IDS; do
    case " $TGAB_ONLY " in *" $id "*) TGAB_DISTINCTIVE=1 ;; esac
done
if [ -z "$TGAB_DISTINCTIVE" ]; then
    echo "the chest at $CX $CY $CZ rolled no abandoned-only id (overlap-only roll); the chest is still identified as the template [18,32,11] abandoned single by the legs17 probe mapping"
else
    echo "the chest at $CX $CY $CZ rolled an abandoned-only id as well"
fi
read -r TGABX TGABY TGABZ <<<"$CX $CY $CZ"
echo "the taiga mss:abandoned single at $TGABX $TGABY $TGABZ rolled $TGAB_STACKS stack(s) wholly in the mss:abandoned union (ids: $TGAB_IDS; detail: $TGAB_DETAIL)"

# Top-up slice: re-probe the three pin-gated families before the PASS line.
source "$E2E_HERE/topup-probe.sh"

echo "PASS: mss:tree_1 placed at 0 100 0 with $MOSS moss_block (0 before, threshold >= 10 of the template's 44); mss:mushroom placed with $MYC mycelium and $RED red_mushroom_block; mss:desert_well placed with $ROOTS mangrove_roots; unknown id refused; mss:desert_pyramid placed at 0 100 1300 with $PYR_SAND sandstone in its volume (0 before, threshold >= 4000 of the start template's 6491), its rare chest at $PYR_CX $PYR_CY $PYR_CZ rolled $STACKS stack(s) wholly in the mss:rare/general union and its mss:general double chest at $DX $DY $DZ rolled $DSTACKS stack(s) wholly in the mss:general union; mss:volcano placed at 0 100 2000 with $VOLC black_concrete in its volume (0 before, threshold >= 2000 of the start template's 2422) and its mss:crystal chest at $CCX $CCY $CCZ rolled $CC_STACKS stack(s) wholly in the mss:crystal union; mss:small_oak_house placed at 0 100 2400 with $STAIRS cobblestone_stairs (0 before, threshold >= 50 of the template's 92) and its mss:houses_uncommon chest at $HUX $HUY $HUZ rolled $HU_STACKS stack(s) wholly in the mss:houses_uncommon union; mss:tree_2 placed at 0 100 3200 with $T2 oak_wood (0 before, threshold >= 20 of the template's 40); mss:small_deepslate_house placed at 0 100 3600 with $DEEP deepslate_tiles (0 before, threshold >= 35 of the template's 71) and its mss:houses_uncommon double chest (first half at $D2X $D2Y $D2Z) rolled $DC2_STACKS stack(s) wholly in the mss:houses_uncommon union; mss:volcano mss:rare chest at $RCX $RCY $RCZ rolled $RC_STACKS stack(s) wholly in the rare+general union; mss:tree_3 placed at 0 100 4000 with $T3 oak_wood (0 before, threshold >= 20 of the template's 40); mss:calcite_house placed at 0 100 4400 with $CAL calcite (0 before, threshold >= 56 of the template's 113) and its mss:houses_rare chest at $HRX $HRY $HRZ rolled $HR_STACKS stack(s) wholly in the mss:houses_rare union; mss:tree_4 placed at 0 100 4800 with $T4 oak_wood (0 before, threshold >= 45 of the template's 90); mss:diorite_house placed at 0 100 5200 with $DIOR stripped_spruce_wood in its +-96 volume y[32,319] (0 before, threshold >= 249 of the start template's 498) and its mss:houses_uncommon chest at $DIORX $DIORY $DIORZ rolled $DIOR_STACKS stack(s) wholly in the mss:houses_uncommon union; mss:tree_5 placed at 0 100 5600 with $T5 oak_wood (0 before, threshold >= 13 of the template's 26); mss:white_house placed at 0 100 6000 with $WHITE bone_block in its +-96 volume y[32,319] (0 before, threshold >= 70 of the start template's 140); mss:tree_6 placed at 0 100 6400 with $T6 moss_block (0 before, threshold >= 17 of the template's 34); mss:jungle placed at 0 100 6800 with $JUNG stone_bricks in its +-96 volume y[32,319] (0 before, threshold >= 112 of the start template's 225); mss:white_house placed at 0 100 7200 with $WHITE2 bone_block (0 before, threshold >= 70 of 140) and its mss:houses_uncommon chest at $WHX $WHY $WHZ rolled $WHITE_STACKS stack(s) wholly in the mss:houses_uncommon union; mss:tree_7 placed at 0 100 7600 with $T7 oak_wood (0 before, threshold >= 18 of the template's 35); mss:red_sand placed at 0 100 8000 with $REDSAND black_terracotta in its +-96 volume y[32,319] (0 before, threshold >= 65 of the start template's 129); the jungle mss:houses_common double chest at $HCX $HCY $HCZ rolled $HC_STACKS stack(s) wholly in the mss:houses_common union ($HC_HALVES half/halves identified); the jungle mss:abandoned double chest halves at -22/212/6807 and -22/212/6808 rolled $AB1_STACKS and $AB2_STACKS stack(s) wholly in the mss:abandoned union; mss:tree_8 placed at 0 100 8400 with $T8 oak_wood (0 before, threshold >= 29 of the template's 58); mss:large_tower placed at 0 100 8800 with $LT stripped_oak_wood in its +-96 volume y[32,319] (0 before, threshold >= 137 of the start template's 273); mss:mangrove placed at 0 100 9200 with $MG mangrove_roots (0 before, threshold >= 59 of the start template's 118); mss:muddy_water_hole placed at 0 100 9600 with $MUD black_terracotta in its +-96 volume y[32,319] (0 before, threshold >= 378 of the start template's 755); the large_tower mss:crystal single at $LTCCX $LTCCY $LTCCZ rolled $LT_CC_STACKS stack(s) wholly in the mss:crystal union; the large_tower mss:rare double left half at -11 256 8796 rolled $LT_R1_STACKS stack(s) wholly in the mss:rare union (right half opened: $LT_R2_OPENED, stacks $LT_R2_STACKS); the large_tower mss:houses_uncommon double halves at -13/268/8793 and -13/268/8794 rolled $LT_HU1_STACKS and $LT_HU2_STACKS stack(s) wholly in the mss:houses_uncommon union; the large_tower mss:stash barrel at $LT_STASHX $LT_STASHY $LT_STASHZ rolled $LT_STASH_STACKS stack(s) wholly in the mss:stash union; the large_tower mss:sparse barrel at $LT_SPARSEX $LT_SPARSEY $LT_SPARSEZ rolled $LT_SPARSE_STACKS stack(s) wholly in the mss:sparse union; the large_tower mss:junk barrel at $LT_JUNKX $LT_JUNKY $LT_JUNKZ rolled $LT_JUNK_STACKS stack(s) wholly in the mss:junk union; the mangrove mss:houses_rare single at $MGHRX $MGHRY $MGHRZ rolled $MG_HSTACKS stack(s) wholly in the mss:houses_rare union; mss:palm_island placed at 0 100 10000 with $PALM cobblestone (0 before, threshold >= 32 of the template's 64); mss:small_pond placed at 0 100 10400 with $POND coarse_dirt (0 before, threshold >= 16 of the template's 31); mss:castle_tower placed at 0 100 10800 with $CASTLE stripped_dark_oak_wood (0 before, threshold >= 88 of the template's 176); the castle_tower_top single at $CTTX $CTTY $CTTZ rolled $CTT_STACKS stack(s) wholly in the mss:castle_tower_top union; mss:small_tower placed at 0 100 11200 with $SMALLTOWER oak_wood (0 before, threshold >= 24 of the template's 48); the small_tower mss:houses_rare single at $STHRX $STHRY $STHRZ rolled $ST_HR_STACKS stack(s) wholly in the mss:houses_rare union; mss:castle_ruin placed at 0 100 11600 with $CASTLE_RUIN stone_bricks (0 before, threshold >= 47 of the template's 94); the castle_ruin mss:crystal single at $CRX $CRY $CRZ rolled $CR_STACKS stack(s) wholly in the mss:crystal union; mss:birch_river placed at 0 100 12000 with $BIRCH birch_wood (0 before, threshold >= 61 of the template's 122); mss:cherry_river placed at 0 100 12400 with $CHERRY cherry_wood (0 before, threshold >= 43 of the template's 86); mss:frozen_pond placed at 0 100 12800 with $FROZEN snow_block (0 before, threshold >= 549 of the template's 1098); mss:nether_portal placed at 0 100 13200 with $NETHERP netherrack (0 before, threshold >= 122 of the template's 244); the nether_portal mss:houses_common single at $NPHCX $NPHCY $NPHCZ rolled $NPHC_STACKS stack(s) wholly in the mss:houses_common union; mss:leaf_hollow placed at 0 100 13600 with $LEAF oak_wood and $LEAFMOSS moss_block in its +-96 volume y[32,319] (0 before, thresholds >= 15 of the start template's 30 and >= 252 of its 503); the leaf_hollow mss:houses_uncommon single at $LFHUX $LFHUY $LFHUZ rolled $LFHU_STACKS stack(s) wholly in the mss:houses_uncommon union; mss:spruce_huts placed at 0 100 14000 with $SPRUCE snow_block (0 before, threshold >= 778 of the template's 1556); the spruce_huts mss:general barrel at $SPGX $SPGY $SPGZ rolled $SPG_STACKS stack(s) wholly in the mss:general union; mss:taiga placed at 0 100 14400 with $PACKED packed_ice (0 before, threshold >= 51 of the template's 101; find-block readback $FB_PACKED) and $TLOG spruce_log (threshold >= 76 of 152); the taiga mss:abandoned single at $TGABX $TGABY $TGABZ rolled $TGAB_STACKS stack(s) wholly in the mss:abandoned union"
