; ENVI Toolbox entry point for Cloud Repair QA.

PRO cloud_repair_qa_extensions_init
  COMPILE_OPT IDL2

  e = ENVI(/CURRENT)
  e.AddExtension, 'Cloud Repair QA', 'cloud_repair_qa', $
    PATH='Cloud Repair QA'
END


PRO cloud_repair_qa
  COMPILE_OPT IDL2

  CATCH, err
  IF err NE 0 THEN BEGIN
    CATCH, /CANCEL
    e = ENVI(/CURRENT)
    IF OBJ_VALID(e) THEN BEGIN
      e.ReportError, 'Cloud Repair QA: ' + !ERROR_STATE.MSG
    ENDIF
    MESSAGE, /RESET
    RETURN
  ENDIF

  e = ENVI(/CURRENT)
  task = ENVITask('CloudRepairQA')
  IF ~OBJ_VALID(task) THEN BEGIN
    MESSAGE, 'Cloud Repair QA custom task was not loaded.'
  ENDIF

  result = e.UI.SelectTaskParameters(task)
  IF result EQ 'Cancel' THEN RETURN

  task.Execute

  outputs = [ $
    task.OUTPUT_ACTION_RASTER, $
    task.OUTPUT_SELECTED_RASTER, $
    task.OUTPUT_RISK_RASTER $
  ]
  FOREACH output, outputs DO BEGIN
    IF OBJ_VALID(output) THEN e.Data.Add, output
  ENDFOREACH
  e.Refresh
END

