use transportDB

db.createCollection("stops")
db.createCollection("buses")

db.stops.insertMany([
  {
    _id: "ST1",
    name: "Central",
    loc: { type: "Point", coordinates: [80.2755, 13.0827] },
    routes: ["21G", "27C"]
  },
  {
    _id: "ST2",
    name: "Egmore",
    loc: { type: "Point", coordinates: [80.2614, 13.0784] },
    routes: ["21G", "12B"]
  },
  {
    _id: "ST3",
    name: "T Nagar",
    loc: { type: "Point", coordinates: [80.2341, 13.0418] },
    routes: ["27C", "5C"]
  },
  {
    _id: "ST4",
    name: "Adyar",
    loc: { type: "Point", coordinates: [80.2574, 13.0012] },
    routes: ["47A", "5C"]
  },
  {
    _id: "ST5",
    name: "Anna Nagar",
    loc: { type: "Point", coordinates: [80.2101, 13.0850] },
    routes: ["21G", "5C"]
  },
  {
    _id: "ST6",
    name: "Koyambedu",
    loc: { type: "Point", coordinates: [80.1948, 13.0694] },
    routes: ["5C"]
  }
])

//output
{
  acknowledged: true,
  insertedIds: {
    '0': 'ST1',
    '1': 'ST2',
    '2': 'ST3',
    '3': 'ST4',
    '4': 'ST5',
    '5': 'ST6'
  }
}

db.buses.insertMany([
  {
    _id: "BUS-101",
    route: "21G",
    loc: { type: "Point", coordinates: [80.2690, 13.0805] },
    speed_kmph: 18,
    updated: ISODate("2026-12-16T08:30:00Z")
  },
  {
    _id: "BUS-102",
    route: "5C",
    loc: { type: "Point", coordinates: [80.2320, 13.0430] },
    speed_kmph: 0,
    updated: ISODate("2026-12-16T08:29:00Z")
  },
  {
    _id: "BUS-103",
    route: "47A",
    loc: { type: "Point", coordinates: [80.2600, 13.0100] },
    speed_kmph: 32,
    updated: ISODate("2026-12-16T08:31:00Z")
  },
  {
    _id: "BUS-104",
    route: "27C",
    loc: { type: "Point", coordinates: [80.2500, 13.0600] },
    speed_kmph: 24,
    updated: ISODate("2026-12-16T07:50:00Z")
  },
  {
    _id: "BUS-105",
    route: "21G",
    loc: { type: "Point", coordinates: [80.2150, 13.0845] },
    speed_kmph: 12,
    updated: ISODate("2026-12-16T08:32:00Z")
  }
])

//output
{
  acknowledged: true,
  insertedIds: {
    '0': 'BUS-101',
    '1': 'BUS-102',
    '2': 'BUS-103',
    '3': 'BUS-104',
    '4': 'BUS-105'
  }
}

// indexes 
db.stops.createIndex({ loc: "2dsphere" })
loc_2dsphere

db.buses.createIndex({ loc: "2dsphere" })
loc_2dsphere

// stops within 3 km of a passenger at [80.2500, 13.0600]
db.stops.find({
  loc: {
    $near: {
      $geometry: {
        type: "Point",
        coordinates: [80.2500, 13.0600]
      },
      $maxDistance: 3000
    }
  }
})

//output
{
  _id: 'ST2',
  name: 'Egmore',
  loc: {
    type: 'Point',
    coordinates: [
      80.2614,
      13.0784
    ]
  },
  routes: [
    '21G',
    '12B'
  ]
}
{
  _id: 'ST3',
  name: 'T Nagar',
  loc: {
    type: 'Point',
    coordinates: [
      80.2341,
      13.0418
    ]
  },
  routes: [
    '27C',
    '5C'
  ]
}

// Find stale buses
db.buses.find({
  updated: {
    $lte: ISODate("2026-12-16T08:20:00Z")
  }
})

//output
{
  _id: 'BUS-104',
  route: '27C',
  loc: {
    type: 'Point',
    coordinates: [
      80.25,
      13.06
    ]
  },
  speed_kmph: 24,
  updated: ISODate('2026-12-16T07:50:00.000Z')
}

// Find stuck buses
db.buses.find({
  speed_kmph: 0
})

//output
{
  _id: 'BUS-102',
  route: '5C',
  loc: {
    type: 'Point',
    coordinates: [
      80.232,
      13.043
    ]
  },
  speed_kmph: 0,
  updated: ISODate('2026-12-16T08:29:00.000Z')
}

// show the number of active buses per route
db.buses.aggregate([
  {
    $match: {
      updated: {
        $gt: ISODate("2026-12-16T08:20:00Z")
      },
      speed_kmph: {
        $gt: 0
      }
    }
  },
  {
    $group: {
      _id: "$route",
      activeBuses: {
        $sum: 1
      }
    }
  },
  {
    $project: {
      _id: 0,
      route: "$_id",
      activeBuses: 1
    }
  }
])

//output
{
  activeBuses: 1,
  route: '47A'
}
{
  activeBuses: 2,
  route: '21G'
}

// Find buses inside the city-centre polygon
db.buses.find({
  loc: {
    $geoWithin: {
      $geometry: {
        type: "Polygon",
        coordinates: [[
          [80.22, 13.03],
          [80.29, 13.03],
          [80.29, 13.09],
          [80.22, 13.09],
          [80.22, 13.03]
        ]]
      }
    }
  }
})

//output
{
  _id: 'BUS-101',
  route: '21G',
  loc: {
    type: 'Point',
    coordinates: [
      80.269,
      13.0805
    ]
  },
  speed_kmph: 18,
  updated: ISODate('2026-12-16T08:30:00.000Z')
}
{
  _id: 'BUS-104',
  route: '27C',
  loc: {
    type: 'Point',
    coordinates: [
      80.25,
      13.06
    ]
  },
  speed_kmph: 24,
  updated: ISODate('2026-12-16T07:50:00.000Z')
}
{
  _id: 'BUS-102',
  route: '5C',
  loc: {
    type: 'Point',
    coordinates: [
      80.232,
      13.043
    ]
  },
  speed_kmph: 0,
  updated: ISODate('2026-12-16T08:29:00.000Z')
}

// update a new bus

db.buses.updateOne(
  { _id: "BUS-104" },
  [{$set: {
        pings: {$slice: [{
              $concatArrays: [
                { $ifNull: ["$pings", []] },
                [{
                    loc: "$loc",
                    speed_kmph: "$speed_kmph",
                    updated: "$updated"
                  }
                ]
              ]
            },-10
          ]
        },
        loc: {
          type: "Point",
          coordinates: [80.2420, 13.0510]
        },
        speed_kmph: 20,
        updated: ISODate("2026-12-16T08:34:00Z")
      }
    }
  ]
);

//output

{
  acknowledged: true,
  insertedId: null,
  matchedCount: 1,
  modifiedCount: 1,
  upsertedCount: 0
}