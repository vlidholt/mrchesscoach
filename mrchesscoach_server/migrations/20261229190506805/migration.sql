BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "chess_game" ADD COLUMN "helpUsed" boolean NOT NULL DEFAULT false;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "coach_trophy" (
    "id" bigserial PRIMARY KEY,
    "userId" uuid,
    "level" bigint NOT NULL,
    "gameId" bigint NOT NULL,
    "moves" bigint NOT NULL,
    "wonAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "coach_trophy_idx" ON "coach_trophy" USING btree ("userId", "level");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "daily_result" (
    "id" bigserial PRIMARY KEY,
    "userId" uuid NOT NULL,
    "day" text NOT NULL,
    "stars" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "daily_result_idx" ON "daily_result" USING btree ("userId", "day");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "guest_ticket" (
    "id" bigserial PRIMARY KEY,
    "secretHash" text NOT NULL,
    "guestId" uuid NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "guest_ticket_secret_idx" ON "guest_ticket" USING btree ("secretHash");
CREATE UNIQUE INDEX "guest_ticket_guest_idx" ON "guest_ticket" USING btree ("guestId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "match_message" (
    "id" bigserial PRIMARY KEY,
    "matchId" bigint NOT NULL,
    "senderId" uuid,
    "reaction" text,
    "text" text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "match_message_idx" ON "match_message" USING btree ("matchId", "id");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "match_seek" (
    "id" bigserial PRIMARY KEY,
    "userId" uuid NOT NULL,
    "tempo" text NOT NULL,
    "rating" bigint NOT NULL,
    "since" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "seenAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "matchId" bigint
);

-- Indexes
CREATE UNIQUE INDEX "match_seek_user_idx" ON "match_seek" USING btree ("userId");
CREATE INDEX "match_seek_tempo_idx" ON "match_seek" USING btree ("tempo", "matchId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "mate_level_result" (
    "id" bigserial PRIMARY KEY,
    "userId" uuid NOT NULL,
    "mateIn" bigint NOT NULL,
    "level" bigint NOT NULL,
    "stars" bigint NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "mate_level_result_idx" ON "mate_level_result" USING btree ("userId", "mateIn", "level");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "player_block" (
    "id" bigserial PRIMARY KEY,
    "userId" uuid NOT NULL,
    "blockedId" uuid NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "player_block_idx" ON "player_block" USING btree ("userId", "blockedId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "player_match" (
    "id" bigserial PRIMARY KEY,
    "whiteId" uuid,
    "blackId" uuid,
    "hostId" uuid,
    "inviteCode" text,
    "tempo" text NOT NULL,
    "rated" boolean NOT NULL,
    "status" text NOT NULL,
    "endReason" text,
    "moves" json NOT NULL,
    "sanMoves" json NOT NULL,
    "fen" text NOT NULL,
    "whiteMs" bigint NOT NULL,
    "blackMs" bigint NOT NULL,
    "turnStartedAt" timestamp without time zone NOT NULL,
    "drawOfferBy" uuid,
    "rematchOfferBy" uuid,
    "rematchId" bigint,
    "whiteRatingBefore" bigint,
    "blackRatingBefore" bigint,
    "whiteRatingAfter" bigint,
    "blackRatingAfter" bigint,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "player_match_white_idx" ON "player_match" USING btree ("whiteId", "status");
CREATE INDEX "player_match_black_idx" ON "player_match" USING btree ("blackId", "status");
CREATE UNIQUE INDEX "player_match_invite_idx" ON "player_match" USING btree ("inviteCode");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "player_profile" (
    "id" bigserial PRIMARY KEY,
    "userId" uuid NOT NULL,
    "name" text NOT NULL,
    "seenAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "player_profile_user_idx" ON "player_profile" USING btree ("userId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "player_rating" (
    "id" bigserial PRIMARY KEY,
    "userId" uuid NOT NULL,
    "tempo" text NOT NULL,
    "rating" double precision NOT NULL DEFAULT 1200.0,
    "deviation" double precision NOT NULL DEFAULT 350.0,
    "volatility" double precision NOT NULL DEFAULT 0.06,
    "wins" bigint NOT NULL DEFAULT 0,
    "draws" bigint NOT NULL DEFAULT 0,
    "losses" bigint NOT NULL DEFAULT 0,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "player_rating_idx" ON "player_rating" USING btree ("userId", "tempo");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "player_report" (
    "id" bigserial PRIMARY KEY,
    "reporterId" uuid NOT NULL,
    "reportedId" uuid NOT NULL,
    "matchId" bigint NOT NULL,
    "reason" text NOT NULL,
    "messages" json NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "player_report_idx" ON "player_report" USING btree ("reportedId");


--
-- MIGRATION VERSION FOR mrchesscoach
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('mrchesscoach', '20261229190506805', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261229190506805', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
