const { Pool } = require('pg');
require('dotenv').config();

const clientsDb = new Pool({
  connectionString: process.env.DATABASE_CLIENTS_URL,
  ssl: process.env.DATABASE_CLIENTS_URL?.includes('sslmode=require')
    ? { rejectUnauthorized: false }
    : false,
});

const operationsDb = new Pool({
  connectionString: process.env.DATABASE_OPERATIONS_URL,
  ssl: process.env.DATABASE_OPERATIONS_URL?.includes('sslmode=require')
    ? { rejectUnauthorized: false }
    : false,
});

module.exports = { clientsDb, operationsDb };