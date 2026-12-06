"""Bael's shareable teacher-report contract. No vault keys or original values."""
from __future__ import annotations
import hashlib
import json
import re
import uuid
from pathlib import Path

TOKEN = re.compile(r"\[\[(PER|RUT|EMAIL|ORG|DIR|TEL|VAL|TXT)_[A-F0-9]{32}\]\]")

class BaelProfile:
    def __init__(self, path: Path):
        raw = json.loads(path.read_text(encoding="utf-8"))
        if raw.get("version") != 1:
            raise ValueError("Perfil Bael incompatible")
        self.vault_id = str(uuid.UUID(raw["vaultID"]))
        self.columns = raw["columns"]
        self.treatments = raw["treatments"]
        if not isinstance(self.columns, dict) or len(set(self.columns.values())) != len(self.columns):
            raise ValueError("Alias Bael ambiguos")
        self.reports = []

    def rename(self, frame, canonical, normalize):
        """Restore schema labels only; all data tokens stay unchanged."""
        by_alias = {}
        for original, alias in self.columns.items():
            name = canonical.get(normalize(original), original)
            if name in by_alias.values():
                raise ValueError("Campos canónicos duplicados en perfil Bael")
            by_alias[alias] = name
        missing = set(by_alias) - set(frame.columns)
        if missing or "_SAFE_ID" not in frame.columns:
            raise ValueError("El Excel protegido no coincide con el perfil Bael")
        output = frame.rename(columns=by_alias)
        for field, kind in [("Rut Docente", "RUT"), ("Nombre Docente", "PER"), ("NRC", None)]:
            if field not in output:
                raise ValueError(f"Falta {field}: debe sustituirse por token, no retirarse")
            for value in output[field]:
                match = TOKEN.fullmatch(str(value))
                if not match or (kind and match.group(1) != kind) or (field == "NRC" and match.group(1) not in {"VAL", "TXT"}):
                    raise ValueError(f"{field} debe contener tokens Bael completos")
        pairs = output.groupby("Rut Docente")["Nombre Docente"].nunique()
        if (pairs != 1).any():
            raise ValueError("Un RUT tiene varias identidades de docente")
        # A tokenized numeric or question/period field must never become zero silently.
        for field in output.columns:
            if field.startswith("Cantidad") or field in ["Inscritos", "N°Encuestas", "Código Pregunta", "Periodo"]:
                if output[field].astype(str).str.contains(r"\[\[", regex=True).any():
                    raise ValueError(f"Conserva {field} para calcular informes")
        return output

    def reference(self, teacher, assignments, document, reports_dir):
        report_id = str(uuid.uuid4())
        period = str(teacher["Periodo"])
        if not re.fullmatch(r"\d{6}", period):
            raise ValueError("El periodo debe conservarse como código de seis dígitos")
        rut, person = str(teacher["Rut Docente"]), str(teacher["Nombre Docente"])
        nrc = sorted(set(assignments["NRC"].astype(str)))
        # Check body, tables and signatures, including tokens fragmented across runs.
        text = "\n".join("".join(p.xpath(".//w:t/text()")) for p in document.element.xpath(".//w:p"))
        if rut not in text or person not in text or any(token not in text for token in nrc):
            raise ValueError("El generador alteró o perdió tokens de identidad")
        folder = reports_dir / "informes"
        folder.mkdir(parents=True, exist_ok=True)
        path = folder / f"{report_id}.docx"
        if path.exists():
            raise ValueError("Conflicto de archivo de informe")
        document.save(path)
        self.reports.append(dict(id=report_id, file=path.relative_to(reports_dir).as_posix(),
                                 sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
                                 person=person, rut=rut, nrc=nrc, period=period))
        return path

    def write_manifest(self, reports_dir):
        path = reports_dir / "bael-manifest.json"
        with path.open("x", encoding="utf-8") as handle:
            json.dump(dict(version=1, vaultID=self.vault_id, reports=self.reports), handle,
                      ensure_ascii=False, indent=2)
