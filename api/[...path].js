"use strict";

const app = require("../backend/app");

module.exports = (req, res) => {
    const requestUrl = req.url || "/";
    const path = requestUrl.split("?")[0];
    if (path === "/health") {
        req.url = requestUrl.replace("/health", "/api/health");
    } else if (path !== "/api" && !path.startsWith("/api/")) {
        req.url = `/api${requestUrl.startsWith("/") ? requestUrl : `/${requestUrl}`}`;
    }
    return app(req, res);
};
