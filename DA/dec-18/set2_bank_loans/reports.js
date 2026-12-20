// run with: mongosh reports.js   (mongodb 8.0)
db = db.getSiblingDB("bankloans");
db.dropDatabase();

db.customers.insertMany([
  { _id: 1, name: "Arun" }, { _id: 2, name: "Bala" }, { _id: 3, name: "Chitra" },
  { _id: 4, name: "Divya" }, { _id: 5, name: "Elan" }, { _id: 6, name: "Farah" }
]);
db.loans.insertMany([
  { _id: 1, customerId: 1, branch: "Anna Nagar", amount: 100000, emi: 9000 },
  { _id: 2, customerId: 1, branch: "T Nagar", amount: 50000, emi: 4500 },
  { _id: 3, customerId: 2, branch: "Anna Nagar", amount: 200000, emi: 9000 },
  { _id: 4, customerId: 3, branch: "Anna Nagar", amount: 80000, emi: 7000 },
  { _id: 5, customerId: 4, branch: "T Nagar", amount: 120000, emi: 10500 },
  { _id: 6, customerId: 5, branch: "Adyar", amount: 300000, emi: 9500 },
  { _id: 7, customerId: 2, branch: "Adyar", amount: 60000, emi: 5300 },
  { _id: 8, customerId: 6, branch: "Adyar", amount: 10000, emi: 900 }   // no repayments yet
]);
db.repayments.insertMany([
  { loanId: 1, paid: new Date("2026-04-05"), amount: 9000 },
  { loanId: 1, paid: new Date("2026-06-05"), amount: 9000 },
  { loanId: 2, paid: new Date("2026-01-10"), amount: 4500 },
  { loanId: 3, paid: new Date("2025-12-10"), amount: 9000 },
  { loanId: 4, paid: new Date("2026-04-05"), amount: 7000 },
  { loanId: 4, paid: new Date("2026-05-20"), amount: 7000 },
  { loanId: 6, paid: new Date("2026-06-01"), amount: 9500 }
]);

// pipeline 1: loans with customer name
print("pipeline 1");
printjson(db.loans.aggregate([
  { $lookup: { from: "customers", localField: "customerId", foreignField: "_id", as: "cust" } },
  { $unwind: "$cust" },
  { $project: { branch: 1, amount: 1, customer: "$cust.name" } },
  { $sort: { _id: 1 } }
]).toArray());

// pipeline 2: loans with total repaid and count (left join style, loan 8 stays with 0)
print("pipeline 2");
printjson(db.loans.aggregate([
  { $lookup: { from: "repayments", localField: "_id", foreignField: "loanId", as: "pays" } },
  { $project: { branch: 1, amount: 1, payments: { $size: "$pays" }, totalPaid: { $sum: "$pays.amount" } } },
  { $sort: { _id: 1 } }
]).toArray());

// pipeline 3: last repayment for each loan
// sub pipeline inside lookup sorts by date and keeps only 1
print("pipeline 3");
printjson(db.loans.aggregate([
  { $lookup: {
      from: "repayments",
      let: { lid: "$_id" },
      pipeline: [
        { $match: { $expr: { $eq: ["$loanId", "$$lid"] } } },
        { $sort: { paid: -1 } },
        { $limit: 1 }
      ],
      as: "last"
  } },
  { $project: { branch: 1, lastPaid: { $first: "$last.paid" }, lastAmount: { $first: "$last.amount" } } },
  { $sort: { _id: 1 } }
]).toArray());
