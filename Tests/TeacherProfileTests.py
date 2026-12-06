"""Synthetic contract tests for the adapter; run with the report generator's Python."""
import importlib.util
import json
from pathlib import Path
import tempfile
import unittest
import uuid
import pandas as pd

spec = importlib.util.spec_from_file_location('bael_profile', Path(__file__).resolve().parents[1] / 'integrations/teacher-reports/bael_profile.py')
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

class TeacherProfileTests(unittest.TestCase):
    def profile(self, folder):
        path = Path(folder) / 'profile.json'
        columns = {'Rut Docente':'Campo 1 · RUT','Nombre Docente':'Campo 2 · Persona','NRC':'Campo 3 · Valor','Cantidad Eval. 1':'Cantidad Eval. 1'}
        path.write_text(json.dumps(dict(version=1, vaultID=str(uuid.uuid4()), columns=columns, treatments={k:'tokenize' for k in list(columns)[:3]})))
        return module.BaelProfile(path)

    def frame(self):
        return pd.DataFrame({'_SAFE_ID':['row-1','row-2'],'Campo 1 · RUT':['[[RUT_'+'A'*32+']]','[[RUT_'+'B'*32+']]'], 'Campo 2 · Persona':['[[PER_'+'C'*32+']]']*2,'Campo 3 · Valor':['[[VAL_'+'D'*32+']]','[[VAL_'+'E'*32+']]'],'Cantidad Eval. 1':[1,2]})

    def test_preserves_tokens_and_keeps_homonyms_distinct(self):
        with tempfile.TemporaryDirectory() as folder:
            profile = self.profile(folder)
            frame = profile.rename(self.frame(), {}, lambda s:s)
            self.assertEqual(frame['Rut Docente'].nunique(),2)
            self.assertEqual(frame['Nombre Docente'].nunique(),1)
            self.assertTrue(frame['Rut Docente'].str.startswith('[[RUT_').all())
            self.assertEqual(frame['Cantidad Eval. 1'].sum(),3)

    def test_rejects_unprotected_identity_and_tokenized_counts(self):
        with tempfile.TemporaryDirectory() as folder:
            profile = self.profile(folder)
            frame = self.frame(); frame.loc[0,'Campo 1 · RUT']='FICTICIO-1'
            with self.assertRaises(ValueError): profile.rename(frame, {}, lambda s:s)
            frame = self.frame(); frame['Cantidad Eval. 1']='[[VAL_'+'F'*32+']]'
            with self.assertRaises(ValueError): profile.rename(frame, {}, lambda s:s)

    def test_rejects_two_names_for_one_identifier(self):
        with tempfile.TemporaryDirectory() as folder:
            profile = self.profile(folder)
            frame = self.frame(); frame.loc[1,'Campo 1 · RUT']=frame.loc[0,'Campo 1 · RUT']; frame.loc[1,'Campo 2 · Persona']='[[PER_'+'F'*32+']]'
            with self.assertRaises(ValueError): profile.rename(frame, {}, lambda s:s)

if __name__ == '__main__': unittest.main()
