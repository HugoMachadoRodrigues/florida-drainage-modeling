# The DRAINMOD arm

Working material for the simulation side of the project, collected off the
Desktop on 28 July 2026. **Most of this directory is deliberately not committed.**

## What is here, and what reaches the remote

| Directory | Contents | Committed? |
|---|---|---|
| `probes/` | PowerShell scripts and notes **we wrote** to probe DRAINMOD's command-line behaviour, output file naming and control-structure options | **yes** |
| `inputs/` | `.gen`, `.prj`, `.sin`, `.mis`, `.wdv` project and example files; the `GILFORDS` soil file; `rosetta.ros`; `dmssections.ini`, `gensections.ini` | no |
| `runs/` | output directories from the probe runs — `.DAY`, `.MON`, `.OUT`, `.CRO`, `.RNK`, `.YLD`, `.OST` | no |
| `software/` | the DRAINMOD 6.1.105 installer, `drainmod6.chm`, the DRAINMOD 7 EULA | no |
| `vendor-docs/` | the installation guide and the soil-input preparation reference | no |

The rule is the one already stated at the top of `.gitignore`: DRAINMOD is
licensed software, so its inputs, outputs, bundled example soils and vendor
documentation stay on this machine for reproducibility but are never pushed.
Only material we authored ourselves goes to the remote. `.gitignore` was
extended when this directory was created, because the original patterns covered
`.DAY` and `.OUT` but not `.MON`, `.CRO`, `.RNK`, `.YLD`, `.OST`, `.lst`,
`.ros`, or the two `.ini` configuration files — all of which would otherwise
have been committed.

## What the probes established

`probes/` is the record of working out how to drive DRAINMOD non-interactively:
which executable produces which output file, how the weir and controlled-drainage
modes are selected, where the daily output lands, and how version 6 differs from
the version the batch scripts were first written against. `drainmod_probe.txt`
is the raw capture; `dmhydro_usage.txt` and `dmsoilp_usage.txt` are the
command-line signatures of the two helper programs.

The run directories in `runs/` are the evidence behind those notes and are kept
so a claim in the notes can be checked, not because any of them is a result.

## Relationship to the manuscript

None directly. The manuscript now in `manuscript/` is a property-level
evaluation and **runs no simulation** — see `docs/12-preregistration.md` for why
that decision was taken. This directory supports the separate question of
whether the retention differences reported in the manuscript move a simulated
water table, which needs sites with known drain geometry. `docs/10-geometry-screen.md`
records why the 68-well design could not supply them.
