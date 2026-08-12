# DRAINMOD file specification

Established by running DRAINMOD 6.1 and 7.0.6 Beta against controlled edits of
their own example projects, and reading what the model echoes back. Nothing here
comes from disassembly; see `drainmodR/LEGAL.md`.

## Invocation

```
DMHYDRO.exe <project.PRJ>
```

One argument. The program prints its own usage when called with none. DRAINMOD 6
additionally ships `BatchRun.exe`, which 7.0.6 Beta does not.

## The files

| file | what it holds |
|---|---|
| `.PRJ` | INI with sections, pointing at every other file |
| `.GEN` | fixed-format Fortran: climate paths, drainage mode and geometry, soil conductivity by depth, trafficability, crop dates, wetlands, output path |
| `.CIN` | crop file, and **the operative weir schedule** |
| `.SIN` | retention curve, drained volume with upward flux, layered conductivity |
| `.MIS` | per-layer retention curves |
| `.WDV` | per-layer drained volume against water-table depth |
| `.RAI` `.TEM` `.PET` `.RAD` | weather, columnar |

`.MIS` and `.WDV` may be left empty in the `.PRJ`; the `.SIN` alone is enough.

## Where controlled drainage is configured, which is not where it looks

The `.GEN` drainage section ends with twelve five-character fields that look like
a weir schedule, and the model echoes them under `DEPTH OF WEIR FROM THE
SURFACE`. **They are not what drives the simulation.** The operative schedule is
in the crop file:

```
*** Weir Control ***
 2
 1 50 1 5015100 110015 75 1 75 1 75 1100 110015 50 1 50 1 50
```

- first line: `INWEIR`, 1 conventional, 2 controlled
- second line: twelve fields of five characters, split (2, 3), giving
  **(day of month, weir depth in cm)**

The example above is a real management calendar: 50 cm in winter holding water,
100 cm in spring for planting, 75 cm through the crop, 100 cm for harvest, back
to 50 cm. The `_Ctrl` variants of the shipped crop files differ from their
conventional twins **in these two lines and nothing else**.

Editing the `.GEN` weir line while the `.CIN` supplies one changes nothing at
all: verified across seven runs in both versions, to six decimal places.
Editing the `.CIN` schedule changes a great deal:

| weir 150 cm all year vs 30 cm May–August | |
|---|---|
| annual drainage | 402.90 → 366.01 cm, **−9.2%** |
| water table, maximum difference | **90.86 cm** |
| water table, mean absolute difference | 9.13 cm |
| days differing by more than 1 cm | 608 of 2,192, **27.7%** |

## Behaviour a writer must account for

**Weir depth is silently clamped to drain depth.** Request 150 cm on a 100 cm
drain and the echo returns 100.0, with no warning. Write 150 and read back 100.

**The output path lives in the `.GEN`**, on the line after
`*** Printout and Input Control ***`, not in the `.PRJ`. Rewriting `Outpath=` in
the `.PRJ` has no effect.

**The first field of that same line controls output detail.** Set it to `1` and
DRAINMOD writes a `.DAY` file whose columns are
`DAY RAIN INFIL ET DRAIN TVOL DDZ DTWT STOR RUNOFF WLOSS`, where `DTWT` is depth
to the water table. Version 6 also writes `.MON`.

**Missing input files fail silently.** The shipped examples carry absolute paths
to `C:\Program Files\...`, a directory that no longer exists, and a run against
them ends in `Stop - Program terminated` or `Return code 999` **without naming
the file it could not open**. Any wrapper must verify every path in the `.PRJ`
before invoking the executable.

**The drainage mode is the integer immediately after the drainage section
header**: 1 free, 2 controlled, 3 subirrigation. The model labels it back in the
run statistics. Mode 2 alone changed drainage by 8% and allowed 304 days of
subirrigation against 0 in mode 1.

## The soil chain, and why this package exists

DRAINMOD needs six soil inputs. Two are measured, the retention curve and the
wilting point, and three are derived from them: Green-Ampt parameters, upward
flux, and the drained volume against water-table depth. The reference report is
explicit that *the slope of the drainage volume-water table depth relationship
is the drainable porosity*.

The companion package reproduces that relation from a measured retention curve by
integrating the hydrostatic-equilibrium profile, and agrees with DRAINMOD's own
`.WDV` to a maximum of **6 × 10⁻⁵ cm** over 603 points across three layers.

In DRAINMOD 7 the derivation runs on van Genuchten parameters, the failing
routine is `HYDK_GENUCHTEN`, and the installation ships a ROSETTA file for the
texture route. That is the route Paper 1 measured against 6,008 Florida curves
and found unable to separate one site from another: at D1 its rank correlation
with the reference was 0.06, and it beat no constant prediction of the mean. That
is the reason for supplying measured curves instead.

## The batch list

DRAINMOD 6.1 ships `BatchRun.exe`, a standalone utility that takes a list of
projects and runs them without further input. Version 7.0.6 Beta does not ship
it. Its list file is plain text, CRLF, every banner exactly 40 characters:

```
***************BEGIN********************
****************************************
Hydrology Files
****************************************
3
C:\DrainMod\inputs\CDP.prj
C:\DrainMod\inputs\DHP.prj
C:\DrainMod\inputs\DYB.prj
****************************************
Nitrogen Files
****************************************
0
****************************************
****************END*********************
```

The count precedes each block and is authoritative: the reader takes that many
lines rather than reading to the next banner. `drainmodR::write_batch_list()` reproduces
the frame exactly, checked against a list saved by the utility itself.

Its own help concedes the failure mode found here by experiment: *"Typical
errors are missing files and out of boundary simulation periods."* The writer
therefore verifies every path before writing, because a missing file ends the
run without naming it.
