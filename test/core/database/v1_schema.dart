/// The tables as schema version 1 created them.
const v1Schema = <String>[
  r'''CREATE TABLE "accounts" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "type" INTEGER NOT NULL, "opening_balance" INTEGER NOT NULL DEFAULT 0)''',
  r'''CREATE TABLE "categories" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "icon" TEXT NOT NULL, "kind" INTEGER NOT NULL, "is_default" INTEGER NOT NULL DEFAULT 0 CHECK ("is_default" IN (0, 1)))''',
  r'''CREATE TABLE "transaction_entries" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "amount" INTEGER NOT NULL, "date" INTEGER NOT NULL, "account_id" INTEGER NOT NULL REFERENCES accounts (id), "category_id" INTEGER NULL REFERENCES categories (id), "note" TEXT NOT NULL DEFAULT '', "type" INTEGER NOT NULL, "to_account_id" INTEGER NULL REFERENCES accounts (id))''',
  r'''CREATE TABLE "recurring_transactions" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "amount" INTEGER NOT NULL, "account_id" INTEGER NOT NULL REFERENCES accounts (id), "category_id" INTEGER NULL REFERENCES categories (id), "note" TEXT NOT NULL DEFAULT '', "type" INTEGER NOT NULL, "frequency" INTEGER NOT NULL, "start_date" INTEGER NOT NULL, "last_generated_date" INTEGER NOT NULL)''',
];
