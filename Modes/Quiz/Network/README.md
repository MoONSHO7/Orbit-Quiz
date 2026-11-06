# Quiz networking

## Description
Quiz session messages, standings and streak handling.

## Purpose
Keep Quiz protocol rules separate from shared message transport.

## Implementation
`Network.xml` loads Quiz networking after shared transport. `ProtocolCodec.lua` validates and formats wire fields.
`Session.lua` owns membership and round transitions. `ResultDelivery.lua` owns the host's bounded receipt mailbox,
from result encoding through acknowledgement, expiry and retries after reconnect or a restriction lift.

## Gotchas
Receipt ownership follows the recipient across membership rotation. The session validates the current membership
before allowing a receipt acknowledgement, and flushes pending receipts before sending the session-end packet.
