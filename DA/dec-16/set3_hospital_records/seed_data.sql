use hospital_db;

insert into department (dept_name) values
('Cardiology'), ('Neurology'), ('Orthopedics'), ('Pediatrics'), ('Dermatology'), ('General Medicine');

insert into doctor (doctor_name, dept_id) values
('Dr. Anand Rao', 1), ('Dr. Bhuvana S', 1), ('Dr. Chetan Mehta', 2), ('Dr. Divya Pillai', 3),
('Dr. Eswar Naidu', 3), ('Dr. Fathima Beevi', 4), ('Dr. Girish Kamath', 5), ('Dr. Harini V', 6),
('Dr. Ismail Shaikh', 6), ('Dr. Janaki Raman', 2);

insert into patient (patient_name, address, phone) values
('Aarav Sharma', '14 Lake View, Chennai', '9100000001'),
('Bindu Menon', '22 Temple Rd, Kochi', '9100000002'),
('Chitra Devi', '5 Anna Salai, Chennai', '9100000003'),
('Dinesh Kumar', '78 MG Road, Bangalore', '9100000004'),
('Esha Gupta', '9 Park St, Kolkata', '9100000005'),
('Farook Basha', '31 Hill Rd, Hyderabad', '9100000006'),
('Geetha Rani', '66 Gandhi Nagar, Madurai', '9100000007'),
('Harish Babu', '40 Church St, Bangalore', '9100000008'),
('Indu Mathew', '12 Marine Dr, Kochi', '9100000009'),
('Joseph Antony', '3 Rose Garden, Chennai', '9100000010');

insert into visit (patient_id, doctor_id, visit_date, diagnosis, prescription) values
(1, 1, '2026-11-02', 'Hypertension', 'Amlodipine 5mg'),
(2, 3, '2026-11-05', 'Migraine', 'Sumatriptan 50mg'),
(3, 4, '2026-11-10', 'Knee pain', 'Ibuprofen 400mg, physio'),
(4, 6, '2026-11-18', 'Viral fever', 'Paracetamol 500mg'),
(5, 7, '2026-11-25', 'Eczema', 'Hydrocortisone cream'),
(6, 8, '2026-12-01', 'Common cold', 'Cetirizine 10mg'),
(7, 2, '2026-12-03', 'Chest pain', 'ECG, Aspirin 75mg'),
(8, 5, '2026-12-07', 'Fracture wrist', 'Cast, Calcium tablets'),
(9, 9, '2026-12-10', 'Diabetes check', 'Metformin 500mg'),
(10, 10, '2026-12-12', 'Vertigo', 'Betahistine 16mg'),
(1, 8, '2026-12-14', 'Seasonal flu', 'Paracetamol 500mg'),
(3, 1, '2026-12-16', 'High cholesterol', 'Atorvastatin 10mg');

insert into billing (visit_id, bill_amount, status) values
(1, 1200.00, 'Paid'),
(2, 1800.00, 'Paid'),
(3, 2500.00, 'Paid'),
(4, 600.00, 'Paid'),
(5, 900.00, 'Open'),
(6, 400.00, 'Paid'),
(7, 3500.00, 'Open'),
(8, 8000.00, 'Open'),
(9, 750.00, 'Paid'),
(10, 1500.00, 'Open'),
(11, 500.00, 'Open'),
(12, 1100.00, 'Open');
