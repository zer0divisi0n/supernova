// Known registers. None is confirmed on an LED Controller yet (#2); the
// comment names the source. NovaMac (MIT): see THIRD_PARTY_NOTICES.md.
// The official docs call it device ID; NovaMac reads it as family ID.
const familyIdRegister = 0x00000002; // official docs, unconfirmed
const hardwareIdRegister = 0x00000000; // NovaMac, unconfirmed
const brightnessRegister = 0x02000001; // official docs, unconfirmed
const presetRegister = 0x13510100; // official docs, unconfirmed
const blackScreenRegister = 0x02000100; // NovaMac, unconfirmed
const testPatternRegister = 0x02000101; // NovaMac, unconfirmed
const freezeRegister = 0x02000102; // NovaMac, unconfirmed
