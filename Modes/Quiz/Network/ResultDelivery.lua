local _, Games = ...
local Quiz = Games.Quiz
local Codec = Quiz.ProtocolCodec
local MAX_RESULT_RECIPIENTS = 32
local MAX_RESULTS_PER_RECIPIENT = 16
local MAX_RESULTS = 256
local RESULT_TTL = 300
local RESULT_RETRY = 5
local RESULT_RESEND_INTERVAL = 2

local Delivery = {}
Quiz.ResultDelivery = Delivery

local function ResultTag(name, id)
    return "result:" .. name:lower() .. ":" .. string.format("%.0f", id)
end

local function RemoveResult(self, recipient, id)
    Games.Comms:Cancel(ResultTag(recipient.name, id))
    recipient.entries[id] = nil
    recipient.count, self.resultCount = recipient.count - 1, self.resultCount - 1
    if recipient.count == 0 then
        self.resultRecipients[recipient.key] = nil
        self.resultRecipientCount = self.resultRecipientCount - 1
    end
end

local function OldestResult(self, recipient)
    local oldest, owner
    for _, candidate in pairs(recipient and { recipient } or self.resultRecipients) do
        for _, entry in pairs(candidate.entries) do
            if
                not oldest
                or entry.expiresAt < oldest.expiresAt
                or entry.expiresAt == oldest.expiresAt and entry.id < oldest.id
            then
                oldest, owner = entry, candidate
            end
        end
    end
    return oldest, owner
end

local function SendRetained(recipient, entry, now)
    local tag = ResultTag(recipient.name, entry.id)
    if now < entry.nextRetryAt or Games.Comms:IsTagBusy(tag) then
        return false
    end
    local sent = Games.Comms:Send(recipient.name, Quiz.id, entry.fields, tag)
    if sent then
        entry.nextRetryAt = now + RESULT_RETRY
    end
    return sent
end

function Delivery:Reset(session)
    session.resultRecipients, session.resultRecipientCount, session.resultCount = {}, 0, 0
end

function Delivery:Send(session, peer)
    local game, result = Quiz.Controller.game, Quiz.Controller.game.lastResult
    local now = GetTime()
    if
        peer.lastResultAckId == result.id
        or peer.lastResultId == result.id and now - peer.lastResultAt < RESULT_RESEND_INTERVAL
    then
        return
    end
    local key = peer.name:lower()
    local recipient = session.resultRecipients[key]
    local entry = recipient and recipient.entries[result.id]
    if not entry then
        if recipient and recipient.count >= MAX_RESULTS_PER_RECIPIENT then
            local oldest = OldestResult(session, recipient)
            RemoveResult(session, recipient, oldest.id)
        end
        while
            session.resultCount >= MAX_RESULTS
            or not recipient and session.resultRecipientCount >= MAX_RESULT_RECIPIENTS
        do
            local oldest, owner = OldestResult(session)
            RemoveResult(session, owner, oldest.id)
        end
        recipient = session.resultRecipients[key]
        if not recipient then
            recipient = { name = peer.name, key = key, count = 0, entries = {} }
            session.resultRecipients[key] = recipient
            session.resultRecipientCount = session.resultRecipientCount + 1
        end
        local answer = game.round.answers[peer.playerKey]
        local fields = Codec.Fields(
            "R",
            session.hostSession,
            result.id,
            result.correctIndex,
            answer and answer.choiceIndex or "",
            answer and Codec.ScoreText(answer.points) or "",
            Codec.ScoreText(Quiz.Controller:GetScore(peer.playerKey)),
            result.correctCount,
            result.totalAnswers,
            result.explanation or "",
            result.packId,
            result.packTitle,
            result.packVersion,
            result.scoringVersion,
            result.duration,
            result.choiceCount,
            answer and string.format("%.17g", answer.elapsed) or "",
            result.fastestName or "",
            result.fastestElapsed and string.format("%.17g", result.fastestElapsed) or "",
            result.rulesKey,
            answer and answer.streak or 0,
            Codec.ScoreText(answer and answer.streakBonus or 0),
            Quiz.StreakSync:Encode(session, result)
        )
        entry = { id = result.id, fields = fields, expiresAt = now + RESULT_TTL, nextRetryAt = 0 }
        recipient.entries[result.id] = entry
        recipient.count, session.resultCount = recipient.count + 1, session.resultCount + 1
    end
    entry.nextRetryAt = 0
    if SendRetained(recipient, entry, now) then
        peer.lastResultId, peer.lastResultAt = result.id, now
    end
end

function Delivery:Retry(session, now)
    for _, recipient in pairs(session.resultRecipients) do
        local nextEntry
        for id, entry in pairs(recipient.entries) do
            if now >= entry.expiresAt then
                RemoveResult(session, recipient, id)
            elseif now >= entry.nextRetryAt and (not nextEntry or id < nextEntry.id) then
                nextEntry = entry
            end
        end
        if nextEntry and session.peers[recipient.key] and not Games.Comms:IsBusy(recipient.name) then
            SendRetained(recipient, nextEntry, now)
        end
    end
end

function Delivery:Flush(session, peer, now)
    local recipient = session.resultRecipients[peer.name:lower()]
    if recipient then
        for _, entry in pairs(recipient.entries) do
            if now < entry.expiresAt then
                entry.nextRetryAt = 0
                SendRetained(recipient, entry, now)
            end
        end
    end
end

function Delivery:Resume(session, now)
    for _, recipient in pairs(session.resultRecipients) do
        for _, entry in pairs(recipient.entries) do
            entry.nextRetryAt = now
        end
    end
end

function Delivery:Acknowledge(session, peer, key, rawID, now)
    local id = Codec.Integer(rawID, 1, Codec.MAX_INTEGER)
    local recipient = session.resultRecipients[key]
    if id and recipient and recipient.entries[id] then
        peer.lastSeen, peer.lastResultAckId = now, math.max(peer.lastResultAckId or 0, id)
        RemoveResult(session, recipient, id)
    end
end
