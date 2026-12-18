# ENVI App Store submission notes

## Runtime type

This package is a native ENVI Toolbox extension and custom Task. It does
not contain a cloud-removal model, QGIS code, Python runtime, network
requests, or model weights.

## Package contents to submit

- `custom_code/CloudRepairQATask.task`
- `custom_code/cloud_repair_qa_task.pro`
- `custom_code/cloud_repair_qa_task_idl93.sav`
- `extensions/cloud_repair_qa.pro`
- `extensions/cloud_repair_qa_idl93.sav`
- README, license, documentation, and sample data

## Review evidence

The following checks were completed locally:

- IDL 9.3 / ENVI 6.3 task template recognition through
  `envitaskengine --compile`
- IDL 8.8 / ENVI 5.6 task template recognition and execution
- IDL 9.3 / ENVI 6.3 task execution with a 128×128×3-band scene
- action, selected-candidate, and risk ENVI rasters created with correct
  dimensions and values
- CSV report generated with 8320 keep, 6912 accept, and 1152 review pixels

Before submitting, include screenshots from the target reviewer ENVI
version and confirm that the App Store still accepts external developer
submissions and that its license terms are compatible with
GPL-2.0-or-later.

