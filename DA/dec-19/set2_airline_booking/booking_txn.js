// mongo version of the seat booking
// NOTE: transactions only work on a replica set (or sharded cluster), not on a standalone mongod.
// for local testing start mongod with --replSet rs0 and run rs.initiate() once.
// run with: mongosh air_db booking_txn.js

db = db.getSiblingDB("air_db");

db.seats.drop();
db.bookings.drop();
db.seats.insertMany([
  { _id: "HX101-1F", flight: "HX101", seat: "1F", status: "AVAILABLE" },
  { _id: "HX101-1E", flight: "HX101", seat: "1E", status: "BOOKED" }
]);

function bookSeat(seatId, paxName, fare) {
  var session = db.getMongo().startSession();
  var seats = session.getDatabase("air_db").seats;
  var bookings = session.getDatabase("air_db").bookings;

  session.startTransaction({ readConcern: { level: "snapshot" }, writeConcern: { w: "majority" } });
  try {
    // update only if seat is still available, so 2 customers cannot both get it
    var r = seats.updateOne(
      { _id: seatId, status: "AVAILABLE" },
      { $set: { status: "BOOKED" } }
    );
    if (r.modifiedCount == 0) {
      throw new Error("seat already booked");
    }
    bookings.insertOne({ seat: seatId, pax: paxName, fare: fare, bookedAt: new Date() });
    session.commitTransaction();
    print(paxName + ": booked " + seatId);
  } catch (e) {
    session.abortTransaction();
    print(paxName + ": failed - " + e.message);
  } finally {
    session.endSession();
  }
}

bookSeat("HX101-1F", "Arun", 5000);
bookSeat("HX101-1F", "Meena", 5000);   // should fail

printjson(db.seats.find().toArray());
printjson(db.bookings.find().toArray());
