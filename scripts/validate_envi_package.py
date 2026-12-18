"""Static validation for the native ENVI Cloud Repair QA package."""

from __future__ import annotations

import json
import os
import re


ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TASK_PATH = os.path.join(ROOT, "custom_code", "CloudRepairQATask.task")
TASK_PRO_PATH = os.path.join(
    ROOT, "custom_code", "cloud_repair_qa_task.pro"
)
EXTENSION_PRO_PATH = os.path.join(
    ROOT, "extensions", "cloud_repair_qa.pro"
)


def _signature_keywords(source):
    match = re.search(
        r"PRO\s+cloud_repair_qa_task\s*,(.*?)\n\s*COMPILE_OPT",
        source,
        re.I | re.S,
    )
    if not match:
        raise RuntimeError("Task procedure signature was not found")
    signature = match.group(1)
    return {
        item.upper()
        for item in re.findall(r"([A-Za-z][A-Za-z0-9_]*)\s*=", signature)
    }


def _block_balance(source, path):
    routines = len(
        re.findall(r"^\s*(?:PRO|FUNCTION)\s+[A-Za-z_]", source, re.I | re.M)
    )
    ends = len(re.findall(r"^\s*END\s*(?:;.*)?$", source, re.I | re.M))
    if routines != ends:
        raise RuntimeError(
            f"{os.path.basename(path)} has {routines} routines but {ends} END lines"
        )


def main():
    with open(TASK_PATH, "r", encoding="utf-8") as stream:
        task = json.load(stream)
    with open(TASK_PRO_PATH, "r", encoding="utf-8") as stream:
        task_pro = stream.read()
    with open(EXTENSION_PRO_PATH, "r", encoding="utf-8") as stream:
        extension_pro = stream.read()

    if task.get("name") != "CloudRepairQA":
        raise RuntimeError("Unexpected task name")
    if task.get("routine", "").lower() != "cloud_repair_qa_task":
        raise RuntimeError("Unexpected task routine")

    parameters = task["parameters"]
    parameter_names = {item["name"].upper() for item in parameters}
    keywords = _signature_keywords(task_pro)
    missing = sorted(parameter_names - keywords)
    if missing:
        raise RuntimeError(
            "Task parameters are missing from IDL signature: "
            + ", ".join(missing)
        )

    by_name = {item["name"].upper(): item for item in parameters}
    for item in parameters:
        uri_param = item.get("uri_param")
        if uri_param:
            if item.get("type", "").upper() != "ENVIRASTER":
                raise RuntimeError(f"{item['name']} has uri_param but is not a raster")
            if uri_param.upper() not in by_name:
                raise RuntimeError(f"{item['name']} references missing {uri_param}")

    if "cloud_repair_qa_extensions_init" not in extension_pro.lower():
        raise RuntimeError("Extension initialization procedure is missing")
    if "e.addextension" not in extension_pro.lower():
        raise RuntimeError("Extension registration is missing")
    if "qgis" in task_pro.lower() or "qgis" in extension_pro.lower():
        raise RuntimeError("ENVI IDL source must not reference QGIS")

    _block_balance(task_pro, TASK_PRO_PATH)
    _block_balance(extension_pro, EXTENSION_PRO_PATH)
    print(
        "Validated ENVI task: {0} parameters, {1} IDL signatures".format(
            len(parameters), len(keywords)
        )
    )


if __name__ == "__main__":
    main()

