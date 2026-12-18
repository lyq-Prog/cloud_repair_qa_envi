; Cloud Repair QA custom ENVI task implementation.

FUNCTION cloud_repair_qa_median_values, values, count
  COMPILE_OPT IDL2

  IF count LE 0 THEN RETURN, !VALUES.F_NAN
  IF count EQ 1 THEN RETURN, values[0]
  RETURN, MEDIAN(values[0:count-1])
END


FUNCTION cloud_repair_qa_check_raster, raster, nCols, nRows, nBands, label
  COMPILE_OPT IDL2

  IF N_ELEMENTS(raster) EQ 0 THEN MESSAGE, label + ' is missing.'
  IF ~OBJ_VALID(raster) THEN MESSAGE, label + ' is not a valid raster.'
  IF raster.NCOLUMNS NE nCols OR raster.NROWS NE nRows THEN BEGIN
    MESSAGE, label + ' does not match the target raster dimensions.'
  ENDIF
  IF raster.NBANDS NE nBands THEN BEGIN
    MESSAGE, label + ' does not match the target band count.'
  ENDIF
  RETURN, 1b
END


FUNCTION cloud_repair_qa_write_byte_raster, referenceRaster, uri, data
  COMPILE_OPT IDL2

  IF N_ELEMENTS(uri) EQ 0 THEN MESSAGE, 'Output raster URI is missing.'
  IF STRLEN(STRTRIM(uri, 2)) EQ 0 THEN MESSAGE, 'Output raster URI is empty.'

  output = ENVIRaster(URI=uri, INHERITS_FROM=referenceRaster, $
    NBANDS=1, DATA_TYPE='byte')
  output.SetData, BYTE(data)
  output.Save
  RETURN, output
END


PRO cloud_repair_qa_task, $
  TARGET_RASTER=targetRaster, $
  CLOUD_MASK_RASTER=cloudMaskRaster, $
  CANDIDATE_1=candidate1, $
  CANDIDATE_2=candidate2, $
  CANDIDATE_3=candidate3, $
  CANDIDATE_4=candidate4, $
  UNCERTAINTY_1=uncertainty1, $
  UNCERTAINTY_2=uncertainty2, $
  UNCERTAINTY_3=uncertainty3, $
  UNCERTAINTY_4=uncertainty4, $
  REFERENCE_1=reference1, $
  REFERENCE_2=reference2, $
  UNCERTAINTY_SCALE=uncertaintyScale, $
  THIN_MAX_RISK=thinMaxRisk, $
  THIN_AGREEMENT_MAX_RISK=thinAgreementMaxRisk, $
  THICK_MAX_RISK=thickMaxRisk, $
  AGREEMENT_MAX_RISK=agreementMaxRisk, $
  REFERENCE_MAX_RISK=referenceMaxRisk, $
  REVIEW_MAX_RISK=reviewMaxRisk, $
  MIN_SUPPORT=minSupport, $
  REPORT_PATH=reportPath, $
  OUTPUT_ACTION_RASTER=outputActionRaster, $
  OUTPUT_ACTION_URI=outputActionUri, $
  OUTPUT_SELECTED_RASTER=outputSelectedRaster, $
  OUTPUT_SELECTED_URI=outputSelectedUri, $
  OUTPUT_RISK_RASTER=outputRiskRaster, $
  OUTPUT_RISK_URI=outputRiskUri

  COMPILE_OPT IDL2

  CATCH, err
  IF err NE 0 THEN BEGIN
    CATCH, /CANCEL
    MESSAGE, 'Cloud Repair QA: ' + !ERROR_STATE.MSG, /NONAME
    RETURN
  ENDIF

  IF N_ELEMENTS(targetRaster) EQ 0 THEN $
    MESSAGE, 'TARGET_RASTER is required.'
  IF N_ELEMENTS(cloudMaskRaster) EQ 0 THEN $
    MESSAGE, 'CLOUD_MASK_RASTER is required.'

  nCols = targetRaster.NCOLUMNS
  nRows = targetRaster.NROWS
  nBands = targetRaster.NBANDS

  IF cloudMaskRaster.NCOLUMNS NE nCols OR $
     cloudMaskRaster.NROWS NE nRows OR cloudMaskRaster.NBANDS NE 1 THEN $
    MESSAGE, 'The cloud mask must be single-band and match the target grid.'

  candidates = OBJARR(4)
  uncertainties = OBJARR(4)
  candidateEnabled = BYTARR(4)

  IF N_ELEMENTS(candidate1) GT 0 THEN BEGIN
    IF OBJ_VALID(candidate1) THEN BEGIN
      candidates[0] = candidate1
      candidateEnabled[0] = 1b
    ENDIF
  ENDIF
  IF N_ELEMENTS(candidate2) GT 0 THEN BEGIN
    IF OBJ_VALID(candidate2) THEN BEGIN
      candidates[1] = candidate2
      candidateEnabled[1] = 1b
    ENDIF
  ENDIF
  IF N_ELEMENTS(candidate3) GT 0 THEN BEGIN
    IF OBJ_VALID(candidate3) THEN BEGIN
      candidates[2] = candidate3
      candidateEnabled[2] = 1b
    ENDIF
  ENDIF
  IF N_ELEMENTS(candidate4) GT 0 THEN BEGIN
    IF OBJ_VALID(candidate4) THEN BEGIN
      candidates[3] = candidate4
      candidateEnabled[3] = 1b
    ENDIF
  ENDIF
  IF TOTAL(candidateEnabled) EQ 0 THEN $
    MESSAGE, 'At least CANDIDATE_1 must be supplied.'

  IF N_ELEMENTS(uncertainty1) GT 0 THEN BEGIN
    IF OBJ_VALID(uncertainty1) THEN uncertainties[0] = uncertainty1
  ENDIF
  IF N_ELEMENTS(uncertainty2) GT 0 THEN BEGIN
    IF OBJ_VALID(uncertainty2) THEN uncertainties[1] = uncertainty2
  ENDIF
  IF N_ELEMENTS(uncertainty3) GT 0 THEN BEGIN
    IF OBJ_VALID(uncertainty3) THEN uncertainties[2] = uncertainty3
  ENDIF
  IF N_ELEMENTS(uncertainty4) GT 0 THEN BEGIN
    IF OBJ_VALID(uncertainty4) THEN uncertainties[3] = uncertainty4
  ENDIF

  FOR i = 0, 3 DO BEGIN
    IF candidateEnabled[i] THEN BEGIN
      dummy = cloud_repair_qa_check_raster(candidates[i], nCols, nRows, $
        nBands, 'Candidate ' + STRING(i + 1))
    ENDIF
    IF OBJ_VALID(uncertainties[i]) THEN BEGIN
      IF uncertainties[i].NCOLUMNS NE nCols OR $
         uncertainties[i].NROWS NE nRows OR uncertainties[i].NBANDS NE 1 THEN $
        MESSAGE, 'Uncertainty ' + STRING(i + 1) + $
          ' must be single-band and match the target grid.'
    ENDIF
  ENDFOR

  referenceEnabled = 0b
  IF N_ELEMENTS(reference1) GT 0 AND N_ELEMENTS(reference2) GT 0 THEN BEGIN
    IF OBJ_VALID(reference1) AND OBJ_VALID(reference2) THEN BEGIN
      dummy = cloud_repair_qa_check_raster(reference1, nCols, nRows, $
        nBands, 'Reference 1')
      dummy = cloud_repair_qa_check_raster(reference2, nCols, nRows, $
        nBands, 'Reference 2')
      referenceEnabled = 1b
    ENDIF
  ENDIF

  targetData = MAKE_ARRAY(nCols, nRows, nBands, /FLOAT)
  candidateData = MAKE_ARRAY(nCols, nRows, nBands, 4, /FLOAT)
  uncertaintyData = MAKE_ARRAY(nCols, nRows, 4, /FLOAT, $
    VALUE=!VALUES.F_NAN)
  referenceData = MAKE_ARRAY(nCols, nRows, nBands, 2, /FLOAT, $
    VALUE=!VALUES.F_NAN)
  bandScale = FLTARR(nBands)

  FOR b = 0, nBands - 1 DO BEGIN
    targetData[*, *, b] = FLOAT(targetRaster.GetData(BANDS=[b]))
    flat = REFORM(targetData[*, *, b])
    good = WHERE(FINITE(flat), goodCount)
    IF goodCount GT 0 THEN BEGIN
      scale = MAX(ABS(flat[good]))
    ENDIF ELSE BEGIN
      scale = 1.0
    ENDELSE
    IF scale LT 1.0e-6 THEN scale = 1.0
    bandScale[b] = scale
  ENDFOR

  FOR i = 0, 3 DO BEGIN
    IF candidateEnabled[i] THEN BEGIN
      FOR b = 0, nBands - 1 DO BEGIN
        candidateData[*, *, b, i] = $
          FLOAT(candidates[i].GetData(BANDS=[b]))
      ENDFOR
    ENDIF
    IF OBJ_VALID(uncertainties[i]) THEN BEGIN
      uncertaintyData[*, *, i] = $
        FLOAT(uncertainties[i].GetData(BANDS=[0])) / uncertaintyScale
    ENDIF
  ENDFOR

  IF referenceEnabled THEN BEGIN
    FOR b = 0, nBands - 1 DO BEGIN
      referenceData[*, *, b, 0] = FLOAT(reference1.GetData(BANDS=[b]))
      referenceData[*, *, b, 1] = FLOAT(reference2.GetData(BANDS=[b]))
    ENDFOR
  ENDIF

  maskData = FLOAT(cloudMaskRaster.GetData(BANDS=[0]))
  action = BYTARR(nCols, nRows)
  selected = BYTARR(nCols, nRows)
  risk = BYTE(MAKE_ARRAY(nCols, nRows, VALUE=255))
  maskCounts = LON64ARR(5)
  actionCounts = LON64ARR(5)
  acceptedCounts = LON64ARR(4)

  FOR y = 0L, nRows - 1 DO BEGIN
    FOR x = 0L, nCols - 1 DO BEGIN
      IF ~FINITE(maskData[x, y]) THEN BEGIN
        maskCounts[4] = maskCounts[4] + 1
        actionCounts[0] = actionCounts[0] + 1
        CONTINUE
      ENDIF

      cloudClass = LONG(ROUND(maskData[x, y]))
      IF cloudClass LT 0 OR cloudClass GT 3 THEN BEGIN
        maskCounts[4] = maskCounts[4] + 1
        actionCounts[0] = actionCounts[0] + 1
        CONTINUE
      ENDIF
      maskCounts[cloudClass] = maskCounts[cloudClass] + 1

      IF cloudClass EQ 0 THEN BEGIN
        action[x, y] = 1
        selected[x, y] = 0
        risk[x, y] = 0
        actionCounts[1] = actionCounts[1] + 1
        CONTINUE
      ENDIF

      valid = BYTARR(4)
      validCount = 0
      FOR i = 0, 3 DO BEGIN
        IF candidateEnabled[i] THEN BEGIN
          ok = 1b
          FOR b = 0, nBands - 1 DO BEGIN
            IF ~FINITE(candidateData[x, y, b, i]) THEN ok = 0b
          ENDFOR
          valid[i] = ok
          validCount = validCount + ok
        ENDIF
      ENDFOR

      IF validCount EQ 0 THEN BEGIN
        action[x, y] = 4
        selected[x, y] = 255
        risk[x, y] = 100
        actionCounts[4] = actionCounts[4] + 1
        CONTINUE
      ENDIF

      consensus = FLTARR(nBands)
      FOR b = 0, nBands - 1 DO BEGIN
        temp = FLTARR(4)
        k = 0
        FOR i = 0, 3 DO BEGIN
          IF valid[i] THEN BEGIN
            temp[k] = candidateData[x, y, b, i]
            k = k + 1
          ENDIF
        ENDFOR
        consensus[b] = cloud_repair_qa_median_values(temp, k)
      ENDFOR

      deviations = FLTARR(4)
      FOR i = 0, 3 DO BEGIN
        IF valid[i] THEN BEGIN
          sumDeviation = 0.0
          FOR b = 0, nBands - 1 DO BEGIN
            sumDeviation = sumDeviation + $
              ABS(candidateData[x, y, b, i] - consensus[b]) / bandScale[b]
          ENDFOR
          deviations[i] = sumDeviation / nBands
        ENDIF
      ENDFOR

      temp = FLTARR(4)
      k = 0
      FOR i = 0, 3 DO BEGIN
        IF valid[i] THEN BEGIN
          temp[k] = deviations[i]
          k = k + 1
        ENDIF
      ENDFOR
      disagreement = cloud_repair_qa_median_values(temp, k)
      IF validCount LT 2 THEN disagreement = 1.0
      IF disagreement LT 0.0 THEN disagreement = 0.0
      IF disagreement GT 1.0 THEN disagreement = 1.0

      bestRisk = 2.0
      bestIndex = 0
      FOR i = 0, 3 DO BEGIN
        IF valid[i] THEN BEGIN
          u = uncertaintyData[x, y, i]
          IF FINITE(u) THEN BEGIN
            IF u LT 0.0 THEN u = 0.0
            IF u GT 1.0 THEN u = 1.0
            dominant = 0.70 * u + 0.30 * deviations[i]
            candidateRisk = dominant + 0.20 * ABS(u - deviations[i])
          ENDIF ELSE BEGIN
            candidateRisk = deviations[i] + 0.25
          ENDELSE
          IF candidateRisk LT 0.0 THEN candidateRisk = 0.0
          IF candidateRisk GT 1.0 THEN candidateRisk = 1.0
          IF candidateRisk LT bestRisk THEN BEGIN
            bestRisk = candidateRisk
            bestIndex = i
          ENDIF
        ENDIF
      ENDFOR

      refRisk = 0.0
      IF referenceEnabled THEN BEGIN
        refValid = 1b
        sumRef = 0.0
        FOR b = 0, nBands - 1 DO BEGIN
          v1 = referenceData[x, y, b, 0]
          v2 = referenceData[x, y, b, 1]
          IF ~FINITE(v1) OR ~FINITE(v2) THEN BEGIN
            refValid = 0b
          ENDIF ELSE BEGIN
            sumRef = sumRef + (0.5 * ABS(v1 - v2)) / bandScale[b]
          ENDELSE
        ENDFOR
        IF refValid THEN BEGIN
          refRisk = sumRef / nBands
        ENDIF ELSE BEGIN
          refRisk = 0.5
        ENDELSE
      ENDIF
      IF refRisk LT 0.0 THEN refRisk = 0.0
      IF refRisk GT 1.0 THEN refRisk = 1.0

      accepted = 0b
      IF cloudClass EQ 1 THEN BEGIN
        accepted = bestRisk LE thinMaxRisk
        IF validCount GE 2 AND disagreement GT thinAgreementMaxRisk THEN $
          accepted = 0b
      ENDIF
      IF cloudClass EQ 2 THEN BEGIN
        accepted = (validCount GE minSupport) AND $
          (disagreement LE agreementMaxRisk) AND $
          (bestRisk LE thickMaxRisk) AND $
          (refRisk LE referenceMaxRisk)
      ENDIF

      IF accepted THEN BEGIN
        action[x, y] = 2
        selected[x, y] = bestIndex + 1
        riskValue = LONG(ROUND(bestRisk * 100.0))
        IF riskValue LT 0 THEN riskValue = 0
        IF riskValue GT 100 THEN riskValue = 100
        risk[x, y] = riskValue
        actionCounts[2] = actionCounts[2] + 1
        acceptedCounts[bestIndex] = acceptedCounts[bestIndex] + 1
      ENDIF ELSE BEGIN
        review = (cloudClass EQ 1 OR cloudClass EQ 2 OR $
          cloudClass EQ 3) AND bestRisk LE reviewMaxRisk
        IF review THEN BEGIN
          action[x, y] = 3
          selected[x, y] = 254
          riskValue = LONG(ROUND(bestRisk * 100.0))
          IF riskValue LT 50 THEN riskValue = 50
          IF riskValue GT 100 THEN riskValue = 100
          risk[x, y] = riskValue
          actionCounts[3] = actionCounts[3] + 1
        ENDIF ELSE BEGIN
          action[x, y] = 4
          selected[x, y] = 255
          risk[x, y] = 100
          actionCounts[4] = actionCounts[4] + 1
        ENDELSE
      ENDELSE
    ENDFOR
  ENDFOR

  outputActionRaster = cloud_repair_qa_write_byte_raster( $
    targetRaster, outputActionUri, action)
  outputSelectedRaster = cloud_repair_qa_write_byte_raster( $
    targetRaster, outputSelectedUri, selected)
  outputRiskRaster = cloud_repair_qa_write_byte_raster( $
    targetRaster, outputRiskUri, risk)

  IF N_ELEMENTS(reportPath) EQ 0 THEN reportPath = ''
  IF STRLEN(STRTRIM(reportPath, 2)) EQ 0 THEN BEGIN
    reportDirectory = FILE_DIRNAME(outputActionUri)
    reportPath = reportDirectory + PATH_SEP() + $
      'cloud_repair_qa_report.csv'
  ENDIF

  OPENW, reportLun, reportPath, /GET_LUN
  PRINTF, reportLun, 'key,value'
  PRINTF, reportLun, 'version,0.2.0'
  PRINTF, reportLun, 'rows,' + STRTRIM(STRING(nRows), 2)
  PRINTF, reportLun, 'columns,' + STRTRIM(STRING(nCols), 2)
  PRINTF, reportLun, 'bands,' + STRTRIM(STRING(nBands), 2)
  PRINTF, reportLun, 'total_pixels,' + $
    STRTRIM(STRING(nRows * nCols), 2)
  PRINTF, reportLun, 'nodata,' + STRTRIM(STRING(actionCounts[0]), 2)
  PRINTF, reportLun, 'keep_original,' + $
    STRTRIM(STRING(actionCounts[1]), 2)
  PRINTF, reportLun, 'accept_candidate,' + $
    STRTRIM(STRING(actionCounts[2]), 2)
  PRINTF, reportLun, 'manual_review,' + $
    STRTRIM(STRING(actionCounts[3]), 2)
  PRINTF, reportLun, 'reject_automatic_repair,' + $
    STRTRIM(STRING(actionCounts[4]), 2)
  PRINTF, reportLun, 'mask_clear,' + $
    STRTRIM(STRING(maskCounts[0]), 2)
  PRINTF, reportLun, 'mask_thin,' + $
    STRTRIM(STRING(maskCounts[1]), 2)
  PRINTF, reportLun, 'mask_thick,' + $
    STRTRIM(STRING(maskCounts[2]), 2)
  PRINTF, reportLun, 'mask_uncertain,' + $
    STRTRIM(STRING(maskCounts[3]), 2)
  PRINTF, reportLun, 'mask_outside,' + $
    STRTRIM(STRING(maskCounts[4]), 2)
  FOR i = 0, 3 DO BEGIN
    PRINTF, reportLun, 'accepted_candidate_' + $
      STRTRIM(STRING(i + 1), 2) + ',' + $
      STRTRIM(STRING(acceptedCounts[i]), 2)
  ENDFOR
  FREE_LUN, reportLun

  RETURN
END

