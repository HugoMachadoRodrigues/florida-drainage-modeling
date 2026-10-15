# Verification log

What was tested, how, and what turned out to be wrong. Errors are recorded rather
than quietly corrected, because several of them were held confidently for a while
and the pattern of how they were caught is worth keeping.

Every finding below came from running the software normally, reading data files,
or reading published documentation. Nothing came from disassembly.

---

## The DRAINMOD command line

`DMHYDRO.exe <project.PRJ>`. One argument.

Learned by running the program with no arguments, which is the documented way:
it printed its own usage. Confirmed by running complete six-year simulations in
both 6.1 and 7.0.6 Beta.

## The drained-volume relation, reproduced independently

DRAINMOD ships a three-layer example soil as two files: `Example_soilwater.mis`,
holding the per-layer retention curves, and `Example_voldrained.wdv`, holding the
drained volume against water-table depth derived from them. Together they close a
validation loop.

The relation was reimplemented in R from published physics: drainage to
equilibrium, integrating the deficit over the hydrostatic profile, and compared
against DRAINMOD's own output at every point:

| layer | depth | points | maximum absolute difference |
|---|---|---|---|
| 1 | 0–25 cm | 201 | 0.000060 cm |
| 2 | 25–30 cm | 201 | 0.000030 cm |
| 3 | 30–120 cm | 201 | 0.000048 cm |

Median relative error 0.0000%, correlation 1.00000000 in each block. The residual
is quadrature resolution.

**A rule discovered on the way:** each `.WDV` block uses only its own layer's
retention curve, extended indefinitely. DRAINMOD does not compose across layers
in that file; composition happens later in the `.SIN`. This was found because a
first attempt matched exactly to 25 cm and then diverged, and 25 cm is where
layer 1 ends.

## Where controlled drainage is configured

**This is the error that took longest to find, and it was visible the whole time.**

The `.GEN` drainage section ends with twelve five-character fields that look like
a weir schedule. DRAINMOD echoes them under `DEPTH OF WEIR FROM THE SURFACE`.
Seven runs across both versions edited that line. Every one produced **zero**
change in the daily series, to six decimal places, in water table and drainage
alike.

The conclusion drawn was that the weir was inert, and that control elevations
would therefore not need collecting in the field. **Both statements were wrong.**

The `.OUT` file prints the weir block **twice**, at lines 127 and 322. Only the
first was ever read. The second sits under `CROP ROTATION NUMBER: 1`, carries the
flag `INWEIR = 2`, and shows a different schedule entirely. The operative one
lives in the **crop file**:

```
*** Weir Control ***
 2
 1 50 1 5015100 110015 75 1 75 1 75 1100 110015 50 1 50 1 50
```

Twelve fields of five characters, split (2, 3), giving **(day of month, weir
depth in cm)**. The shipped `_Ctrl` crop files differ from their conventional
twins in exactly these two lines and nothing else.

Editing that schedule instead:

| weir at 150 cm all year, against 30 cm May–August | |
|---|---|
| annual drainage | 402.90 → 366.01 cm, **−9.2%** |
| water table, maximum difference | **90.86 cm** |
| water table, mean absolute difference | 9.13 cm |
| days differing by more than 1 cm | 608 of 2,192, **27.7%** |

The official help confirms the architecture without resolving it: both the
Drainage Design and the Crop sections list "Weir Settings", and the pages that
would explain the precedence contain only screenshots. **The experiment remains
the authority.**

## Drainage mode

The integer immediately after the drainage section header. Established by three
shipped projects, `CDP`, `SIP`, `DHP`, that carry **byte-identical drainage
geometry** and differ only in that integer, and by the `.PRJ` key `DrainMode`
matching it.

1 free, 2 controlled, 3 subirrigation. The model labels it back in the run
statistics. Mode alone moved annual drainage by 8% and produced 304 days of
subirrigation against 0.

## Behaviour that is not documented

**Weir depth is silently clamped to drain depth.** Request 150 cm on a 100 cm
drain and the echo returns 100.0, no warning. This was what made the schedule
encoding hard to read at first: a requested 120 came back as 100.

**The output path is in the `.GEN`**, on the line after
`*** Printout and Input Control ***`, not in the `.PRJ`. Rewriting `Outpath=`
does nothing.

**The first field of that line controls output detail.** Set to `1`, DRAINMOD
writes a `.DAY` file with columns
`DAY RAIN INFIL ET DRAIN TVOL DDZ DTWT STOR RUNOFF WLOSS`, where `DTWT` is depth
to water table. Version 6 also writes `.MON`.

**Missing input files fail without naming themselves.** A run against a project
whose soil or weather file is absent ends at `Stop - Program terminated` or
`Return code 999`, and the log says nothing about which file. The examples
shipped with version 6 are themselves broken this way, pointing at
`C:\Program Files\...`, a directory that no longer exists. The utility's own help
concedes it: *"Typical errors are missing files."*

**Version 7.0.6 Beta derives soil inputs from van Genuchten parameters.** The
1994 tabular soil-preparation format overflows an array in routine
`HYDK_GENUCHTEN`, and the installation ships `soils/rosetta.ros`. That is the
texture route Paper 1 measured at a concordance of 0.06 or below.

**Version 6.1 ships `BatchRun.exe`; 7.0.6 Beta does not.** Its list format is
recorded in [`03-drainmod-file-spec.md`](../archive/field-scale/03-drainmod-file-spec.md) and is
reproduced exactly by `drainmodR::write_batch_list()`, checked against a list the
utility itself saved.

---

## Errors made and corrected

Kept because each was held with confidence and each was caught by a specific
mechanism, which is the useful part.

**"Public data does not give the drainage network geometry."** Stated twice, and
written into a document intended for a supervisor, without a single query having
been run. Three API calls disproved it: NHD carries ditches statewide and spacing
follows from length per unit area. Caught because the reader asked for
verification.

**"The weir is inert; control elevations need not be collected."** Wrong, as
above. Caught by testing the shipped controlled-drainage example rather than an
edited subirrigation one, and by finally reading the second half of an output
file that had been open on screen for hours.

**A reconstruction offset attributed to the stored analysis.** A rebuilt event
set gave +139% where the stored figure was +174%, and the stored figure was
questioned. The rebuild was wrong on two counts: rain on day *t* was paired with
the rise from *t−1* to *t*, which is causally backwards, and a `depth > 0` filter
was missing. With both fixed the rebuild reproduced every stored number exactly.
Caught by refusing to accept the discrepancy and hunting the filter.

**A pre-registered control that was invalid.** `mtry = 2` was registered as
"matched to the base rung" in a random-forest comparison. Holding `mtry` low
while the predictor count rises from 6 to 34 does not equalise anything, it
collapses the base predictors' chance of being offered. The setting was withdrawn
as invalid rather than reported as a negative result.

**Running a test before establishing a baseline.** The version 6 weir test was
run on edited files without first confirming that the unedited project ran at
all. It did not, for an unrelated reason, the stale paths above, and the null
result would have been meaningless. Caught only because the console output was
read carefully.
