/// <reference path="../pb_data/types.d.ts" />
// The shared demo account (public credentials, reset daily by tool/seed_demo.py)
// cannot change its own e-mail or password, nor delete itself: one visitor must
// not lock the next one out. Every other account keeps the owner rules of
// 1792800300_users.js. The e-mail is the DemoAccount.email of the app.
const DEMO_EMAIL = "demo@tektonsoftware.com.br";
const OWNER = "id = @request.auth.id";
const NOT_DEMO = 'email != "' + DEMO_EMAIL + '"';

migrate((app) => {
  const users = app.findCollectionByNameOrId("users");
  users.updateRule =
    OWNER + " && (" + NOT_DEMO + " || (@request.body.email:isset = false && @request.body.password:isset = false))";
  users.deleteRule = OWNER + " && " + NOT_DEMO;
  app.save(users);
}, (app) => {
  const users = app.findCollectionByNameOrId("users");
  users.updateRule = OWNER;
  users.deleteRule = OWNER;
  app.save(users);
});
