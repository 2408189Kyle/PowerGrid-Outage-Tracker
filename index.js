"use strict";

const express = require("express");
const backend = require("./backend/app");

const app = express();
app.use(backend);

module.exports = app;
