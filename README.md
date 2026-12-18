# Cloud Repair QA for ENVI

Cloud Repair QA is a native ENVI Toolbox extension and custom task for
auditing outputs from multiple cloud-removal tools. It does not generate a
new cloud-removed image.

The extension accepts a target raster, a four-class cloud mask, up to four
candidate cloud-removal rasters, optional uncertainty rasters, and optional
historical references. It writes:

- an action raster: `0` outside analysis, `1` keep original, `2` accept,
  `3` review, `4` reject;
- a selected-candidate raster: `0` none, `1..4` candidate number,
  `254` review, `255` reject;
- a risk raster from `0` to `100`;
- a CSV audit report.

## Repository layout

- `custom_code/CloudRepairQATask.task`: ENVI Task template.
- `custom_code/cloud_repair_qa_task.pro`: IDL task implementation.
- `custom_code/cloud_repair_qa_task_idl93.sav`: ENVI 6.3 runtime SAVE file.
- `extensions/cloud_repair_qa.pro`: ENVI Toolbox extension entry point.
- `extensions/cloud_repair_qa_idl93.sav`: ENVI 6.3 extension SAVE file.
- `docs/INSTALL_ENVI.md`: installation and runtime instructions.
- `docs/TASK_PARAMETERS.md`: input and output parameter reference.
- `samples/`: deterministic test scene.
- `scripts/`: validation, example execution, and package build tools.

## Installation

Run the included installer:

```powershell
powershell -ExecutionPolicy Bypass -File .\install_cloud_repair_qa.ps1
```

The installer copies `custom_code/*` and `extensions/*` to the current
user's ENVI directories. For ENVI 6.x on Windows these are typically:

```text
%USERPROFILE%\.idl\envi\custom_code_6_3
%USERPROFILE%\.idl\envi\extensions_6_3
```

To install manually, copy the contents of `custom_code/` into
`custom_code_*` and the contents of `extensions/` into `extensions_*`.
Alternatively, set `ENVI_CUSTOM_CODE` to the `custom_code` directory and
`ENVI_EXTENSIONS` to the `extensions` directory.

Restart ENVI. **Cloud Repair QA** will appear in the Toolbox under
**Cloud Repair QA**. It can also be called from IDL:

```idl
e = ENVI(/CURRENT)
task = ENVITask('CloudRepairQA')
result = e.UI.SelectTaskParameters(task)
```

## Runtime requirements

- ENVI 5.6 / IDL 8.8 and ENVI 6.3 / IDL 9.3 were tested with the real
  ENVI Task Engine.
- No QGIS, Python, GDAL Python bindings, network access, or model weights.
- The first ENVI port processes complete raster arrays in memory. Use small
  or tiled inputs for very large scenes; a future release can replace this
  with tile-level processing.

The package includes `cloud_repair_qa_idl93.sav` and
`cloud_repair_qa_task_idl93.sav` for ENVI 6.3 runtime-only installations.
ENVI 5.6 has been verified using the source `.pro` files.

## License

GPL-2.0-or-later. See `LICENSE`.

