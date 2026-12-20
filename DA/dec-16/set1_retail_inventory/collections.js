// mongosh script, run with: mongosh collections.js
use('retail_mongo');

db.reviews.drop();

db.createCollection('reviews', {
  validator: {
    $jsonSchema: {
      bsonType: 'object',
      required: ['sku', 'customer', 'rating', 'comment', 'created_at'],
      properties: {
        sku: { bsonType: 'string', description: 'sku from the sql product table' },
        customer: { bsonType: 'string' },
        rating: { bsonType: 'int', minimum: 1, maximum: 5 },
        comment: { bsonType: 'string', maxLength: 1000 },
        tags: { bsonType: 'array', items: { bsonType: 'string' } },
        created_at: { bsonType: 'date' }
      }
    }
  }
});

// insertMany
db.reviews.insertMany([
  { sku: 'LAP-001', customer: 'Anu',    rating: 5, comment: 'Fast and light, battery lasts all day', tags: ['battery', 'speed'], created_at: new Date('2026-09-01') },
  { sku: 'LAP-001', customer: 'Ravi',   rating: 3, comment: 'Good but the fan is loud', tags: ['noise'], created_at: new Date('2026-09-05') },
  { sku: 'PHN-001', customer: 'Meena',  rating: 4, comment: 'Camera is great in daylight', tags: ['camera'], created_at: new Date('2026-09-07') },
  { sku: 'PHN-002', customer: 'Kiran',  rating: 2, comment: 'Slow after one month', created_at: new Date('2026-09-10') },
  { sku: 'TAB-001', customer: 'Sana',   rating: 5, comment: 'Perfect for reading', tags: ['display'], created_at: new Date('2026-09-12') },
  { sku: 'MON-001', customer: 'Vikram', rating: 4, comment: 'Colours are nice for the price', created_at: new Date('2026-09-15') }
]);

// find
print('reviews with rating >= 4:');
printjson(db.reviews.find({ rating: { $gte: 4 } }, { _id: 0, sku: 1, customer: 1, rating: 1 }).toArray());

// updateOne
db.reviews.updateOne(
  { sku: 'LAP-001', customer: 'Ravi' },
  { $set: { rating: 4, comment: 'Fan noise fixed after firmware update' } }
);

// deleteOne
db.reviews.deleteOne({ sku: 'PHN-002', customer: 'Kiran' });

// this one should fail validation (rating 9, no comment)
try {
  db.reviews.insertOne({ sku: 'KEY-001', customer: 'Test', rating: 9, created_at: new Date() });
} catch (e) {
  print('validation error: ' + e.message);
}

print('count now: ' + db.reviews.countDocuments());
