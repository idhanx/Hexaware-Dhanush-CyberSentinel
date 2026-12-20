// mongodb pipelines for retail sales (mongosh)
// run: mongosh --port 27017 reports.js
db = db.getSiblingDB("retail_db");

// sample data, one document per order with items inside
db.orders.drop();
db.orders.insertMany([
  { orderId: 1, custId: 1, name: "Arun Kumar", city: "Chennai", orderDate: new Date("2026-10-03"),
    items: [ { prod: "Laptop", category: "Electronics", qty: 1, price: 55000 }, { prod: "Mouse", category: "Electronics", qty: 2, price: 500 } ] },
  { orderId: 2, custId: 1, name: "Arun Kumar", city: "Chennai", orderDate: new Date("2026-10-15"),
    items: [ { prod: "Office Chair", category: "Furniture", qty: 1, price: 6500 }, { prod: "Notebook", category: "Stationery", qty: 10, price: 60 } ] },
  { orderId: 3, custId: 2, name: "Priya Nair", city: "Kochi", orderDate: new Date("2026-10-15"),
    items: [ { prod: "Keyboard", category: "Electronics", qty: 1, price: 1200 }, { prod: "Mouse", category: "Electronics", qty: 1, price: 500 } ] },
  { orderId: 4, custId: 3, name: "Rahul Verma", city: "Delhi", orderDate: new Date("2026-10-28"),
    items: [ { prod: "Laptop", category: "Electronics", qty: 1, price: 55000 } ] },
  { orderId: 5, custId: 1, name: "Arun Kumar", city: "Chennai", orderDate: new Date("2026-11-02"),
    items: [ { prod: "Pen Pack", category: "Stationery", qty: 5, price: 120 }, { prod: "Notebook", category: "Stationery", qty: 3, price: 60 } ] },
  { orderId: 6, custId: 4, name: "Sneha Rao", city: "Chennai", orderDate: new Date("2026-11-02"),
    items: [ { prod: "Keyboard", category: "Electronics", qty: 2, price: 1200 } ] },
  { orderId: 7, custId: 5, name: "Karthik S", city: "Bangalore", orderDate: new Date("2026-11-10"),
    items: [ { prod: "Office Chair", category: "Furniture", qty: 1, price: 6500 }, { prod: "Mouse", category: "Electronics", qty: 1, price: 500 } ] },
  { orderId: 8, custId: 2, name: "Priya Nair", city: "Kochi", orderDate: new Date("2026-11-20"),
    items: [ { prod: "Pen Pack", category: "Stationery", qty: 10, price: 120 } ] },
  { orderId: 9, custId: 1, name: "Arun Kumar", city: "Chennai", orderDate: new Date("2026-11-25"),
    items: [ { prod: "Keyboard", category: "Electronics", qty: 1, price: 1200 }, { prod: "Pen Pack", category: "Stationery", qty: 2, price: 120 } ] },
  { orderId: 10, custId: 6, name: "Meena Iyer", city: "Chennai", orderDate: new Date("2026-12-01"),
    items: [ { prod: "Office Chair", category: "Furniture", qty: 2, price: 6500 } ] },
  { orderId: 11, custId: 3, name: "Rahul Verma", city: "Delhi", orderDate: new Date("2026-12-01"),
    items: [ { prod: "Mouse", category: "Electronics", qty: 1, price: 500 }, { prod: "Keyboard", category: "Electronics", qty: 1, price: 1200 } ] },
  { orderId: 12, custId: 2, name: "Priya Nair", city: "Kochi", orderDate: new Date("2026-12-05"),
    items: [ { prod: "Laptop", category: "Electronics", qty: 1, price: 55000 } ] },
  { orderId: 13, custId: 5, name: "Karthik S", city: "Bangalore", orderDate: new Date("2026-12-05"),
    items: [ { prod: "Notebook", category: "Stationery", qty: 20, price: 60 } ] },
  { orderId: 14, custId: 6, name: "Meena Iyer", city: "Chennai", orderDate: new Date("2026-12-12"),
    items: [ { prod: "Pen Pack", category: "Stationery", qty: 5, price: 120 }, { prod: "Mouse", category: "Electronics", qty: 1, price: 500 } ] }
]);

// report 1 : month wise sales
print("month wise sales");
db.orders.aggregate([
  { $match: { orderDate: { $gte: new Date("2026-10-01"), $lt: new Date("2027-01-01") } } },
  { $unwind: "$items" },
  { $group: {
      _id: { $dateToString: { format: "%Y-%m", date: "$orderDate" } },
      orders: { $addToSet: "$orderId" },
      sales: { $sum: { $multiply: ["$items.qty", "$items.price"] } }
  } },
  { $project: { _id: 0, month: "$_id", orders: { $size: "$orders" }, sales: 1 } },
  { $sort: { month: 1 } }
]).forEach(d => print(JSON.stringify(d)));

// report 2 : top products by revenue
print("top 5 products");
db.orders.aggregate([
  { $match: { orderDate: { $gte: new Date("2026-10-01") } } },
  { $unwind: "$items" },
  { $group: {
      _id: "$items.prod",
      units: { $sum: "$items.qty" },
      revenue: { $sum: { $multiply: ["$items.qty", "$items.price"] } }
  } },
  { $sort: { revenue: -1 } },
  { $limit: 5 }
]).forEach(d => print(JSON.stringify(d)));

// report 3 : average basket value per city
print("average basket per city");
db.orders.aggregate([
  { $match: { orderDate: { $gte: new Date("2026-10-01") } } },
  // total of each order first
  { $addFields: { basket: { $sum: { $map: { input: "$items", as: "i", in: { $multiply: ["$$i.qty", "$$i.price"] } } } } } },
  { $group: { _id: "$city", orders: { $sum: 1 }, avgBasket: { $avg: "$basket" } } },
  { $project: { _id: 0, city: "$_id", orders: 1, avgBasket: { $round: ["$avgBasket", 2] } } },
  { $sort: { avgBasket: -1 } }
]).forEach(d => print(JSON.stringify(d)));
