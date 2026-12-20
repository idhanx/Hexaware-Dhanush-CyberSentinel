// mongosh script
use('hospital_mongo');

db.clinical_notes.drop();

// only a few fields are fixed, rest can change from note to note
db.createCollection('clinical_notes', {
  validator: {
    $jsonSchema: {
      bsonType: 'object',
      required: ['patient_id', 'visit_id', 'note_type', 'diagnosis', 'created_at'],
      properties: {
        patient_id: { bsonType: 'int' },
        visit_id: { bsonType: 'int' },
        note_type: { enum: ['consultation', 'lab', 'surgery'] },
        diagnosis: { bsonType: 'string' },
        created_at: { bsonType: 'date' }
      }
    }
  },
  validationAction: 'error'
});

db.clinical_notes.insertMany([
  // shape 1: consultation note with vitals and symptoms
  {
    patient_id: 1, visit_id: 1, note_type: 'consultation', diagnosis: 'Hypertension',
    symptoms: ['headache', 'dizziness'],
    vitals: { bp: '150/95', pulse: 82, temp_c: 36.8 },
    advice: 'Reduce salt, review after 2 weeks',
    created_at: new Date('2026-11-02')
  },
  {
    patient_id: 3, visit_id: 3, note_type: 'consultation', diagnosis: 'Knee pain',
    symptoms: ['pain while walking'],
    vitals: { bp: '120/80', pulse: 74 },
    created_at: new Date('2026-11-10')
  },
  // shape 2: lab note with a list of tests and no vitals
  {
    patient_id: 7, visit_id: 7, note_type: 'lab', diagnosis: 'Chest pain',
    tests: [
      { name: 'ECG', result: 'normal' },
      { name: 'Troponin', result: 'slightly high', unit: 'ng/mL', value: 0.06 }
    ],
    lab_name: 'City Labs',
    created_at: new Date('2026-12-03')
  },
  {
    patient_id: 9, visit_id: 9, note_type: 'lab', diagnosis: 'Diabetes check',
    tests: [{ name: 'HbA1c', result: '7.2', unit: '%' }],
    created_at: new Date('2026-12-10')
  },
  {
    patient_id: 1, visit_id: 11, note_type: 'consultation', diagnosis: 'Hypertension',
    symptoms: [],
    vitals: { bp: '138/88', pulse: 78 },
    created_at: new Date('2026-12-14')
  }
]);

// query by diagnosis
print('Hypertension notes:');
printjson(db.clinical_notes.find({ diagnosis: 'Hypertension' }, { _id: 0, patient_id: 1, note_type: 1, created_at: 1 }).toArray());

// notes that have a tests array (lab shape only)
print('lab notes: ' + db.clinical_notes.countDocuments({ tests: { $exists: true } }));

// this should fail, note_type not allowed and diagnosis missing
try {
  db.clinical_notes.insertOne({ patient_id: 2, visit_id: 2, note_type: 'random', created_at: new Date() });
} catch (e) {
  print('validation error: ' + e.message);
}
