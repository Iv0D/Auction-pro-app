import { defineRailway, github, mysql, project, service } from "railway/iac";

export default defineRailway((context) => {
  const repository = "Iv0D/Auction-pro-app";
  const branch = "railway-demo";
  const database = mysql("mysql");

  const api = service("api", {
    source: github(repository, { branch, rootDirectory: "backend" }),
    healthcheck: "/auctions",
    env: {
      PORT: "8080",
      SERVER_FORWARD_HEADERS_STRATEGY: "framework",
      SPRING_PROFILES_ACTIVE: "local",
      SPRING_DATASOURCE_HIKARI_INITIALIZATION_FAIL_TIMEOUT: "60000",
      DEMO_DATA: "true",
      REGISTRATION_ENABLED: "false",
      DEMO_BUYER_PASSWORD: context.shared.DEMO_BUYER_PASSWORD,
      DEMO_OPERATOR_PASSWORD: context.shared.DEMO_OPERATOR_PASSWORD,
      JWT_SECRET: context.shared.JWT_SECRET,
      DB_URL: "jdbc:mysql://${{mysql.MYSQLHOST}}:${{mysql.MYSQLPORT}}/${{mysql.MYSQLDATABASE}}",
      DB_USERNAME: database.env.MYSQLUSER,
      DB_PASSWORD: database.env.MYSQLPASSWORD,
    },
  });

  const web = service("web", {
    source: github(repository, { branch, rootDirectory: "frontend" }),
    healthcheck: "/api/auctions",
    env: {
      PORT: "8080",
      BACKEND_ADDRESS: "${{api.RAILWAY_PRIVATE_DOMAIN}}:8080",
    },
  });

  return project("auctionpro-demo", { resources: [database, api, web] });
});
