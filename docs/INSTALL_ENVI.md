# Installing Cloud Repair QA in ENVI

## Supported versions

The package has been executed successfully with:

- ENVI 5.6 / IDL 8.8 Task Engine
- ENVI 6.3 / IDL 9.3 Task Engine

## Recommended installation

Run `install_cloud_repair_qa.ps1` from PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\install_cloud_repair_qa.ps1
```

The script copies:

- `CloudRepairQATask.task` and the task `.pro`/`.sav` files into the
  current user's ENVI `custom_code*` directories;
- `cloud_repair_qa.pro`/`.sav` into the ENVI `extensions*` directories.

Restart ENVI. The extension appears in the Toolbox under
**Cloud Repair QA**.

## Manual deployment

For ENVI 6.3 on Windows, copy the contents of the repository's
`custom_code/` folder:

```text
CloudRepairQATask.task
cloud_repair_qa_task.pro
```

into:

```text
%USERPROFILE%\.idl\envi\custom_code6_3
```

Copy the contents of the repository's `extensions/` folder:

```text
cloud_repair_qa.pro
```

into:

```text
%USERPROFILE%\.idl\envi\extensions6_3
```

For ENVI 5.6 use `custom_code5_6` and `extensions5_6` instead.

If the `.sav` files are used, place the SAV matching the IDL version in
the same directories. Source `.pro` files are recommended for ENVI+IDL
users; `.sav` files allow ENVI runtime-only users to run the same tools.
This package includes IDL 9.3 SAV files for ENVI 6.3. ENVI 5.6 has been
verified with the source `.pro` files.

## Command-line test

Set `ENVI_CUSTOM_CODE` to this repository's `custom_code` directory, then
query the task:

```powershell
$env:ENVI_CUSTOM_CODE = "D:\path\to\cloud_repair_qa\custom_code"
'{"taskName":"QueryTask","inputParameters":{"Task_Name":"CloudRepairQA"}}' |
  & 'D:\ENVI63\ENVI63\IDL93\bin\bin.x86_64\envitaskengine.bat' --compile
```

## GUI use

1. Start ENVI.
2. Open **Toolbox → Cloud Repair QA → Cloud Repair QA**.
3. Select the target raster, cloud mask, and one to four candidate
   rasters.
4. Optionally select uncertainty and historical reference rasters.
5. Select output filenames and run the task.
6. Add the action, selected-candidate, and risk rasters to a view for
   review.

The audit CSV is written beside the action raster unless `REPORT_PATH` is
set.

