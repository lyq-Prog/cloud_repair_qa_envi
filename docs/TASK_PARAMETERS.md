# Cloud Repair QA ENVI task parameters

## Cloud mask

Single-band raster:

| Value | Meaning |
|---|---|
| 0 | clear |
| 1 | thin cloud |
| 2 | thick cloud |
| 3 | uncertain cloud class |
| other / NoData | outside analysis |

## Candidate inputs

`CANDIDATE_1` is required. `CANDIDATE_2` through `CANDIDATE_4` are
optional. Every candidate must match the target raster in columns, rows,
and band count.

`UNCERTAINTY_1` through `UNCERTAINTY_4` are optional single-band rasters
paired with the corresponding candidate. Higher values mean less
reliability. Raw values are divided by `UNCERTAINTY_SCALE` and clipped to
`[0, 1]`.

`REFERENCE_1` and `REFERENCE_2` are optional. When both are present, their
robust dispersion is used as a temporal-instability check for thick-cloud
acceptance.

## Decision thresholds

- `THIN_MAX_RISK`: default `0.55`.
- `THIN_AGREEMENT_MAX_RISK`: default `0.35`.
- `THICK_MAX_RISK`: default `0.35`.
- `AGREEMENT_MAX_RISK`: default `0.18`.
- `REFERENCE_MAX_RISK`: default `0.20`.
- `REVIEW_MAX_RISK`: default `0.85`.
- `MIN_SUPPORT`: default `2` valid candidates for thick cloud.

The default policy is conservative. Clear pixels keep the original value.
Insufficient or conflicting thick-cloud evidence is sent to review or
rejected.

## Outputs

### Action map

- `0`: outside analysis / NoData
- `1`: keep original target pixel
- `2`: accept a candidate
- `3`: manual review
- `4`: reject automatic repair

### Selected-candidate map

- `0`: no candidate selected
- `1..4`: selected candidate number
- `254`: review
- `255`: reject

### Risk map

Values are `0..100`; higher means less reliable. `255` marks pixels outside
the analysis. This is a decision-risk index, not a calibrated probability.

### CSV report

The CSV report contains dimensions, decision counts, mask-class counts, and
how many accepted pixels selected each candidate.

