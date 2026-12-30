extends RefCounted

# All death, rescue and guild debt numbers live here.

const BILL_BED := 100
const BILL_TREATMENT := 250
const BILL_RESCUE_REWARD := 650
const BILL_TOTAL := BILL_BED + BILL_TREATMENT + BILL_RESCUE_REWARD

const DEBT_CAP := 3000
const REWARD_DEBT_SHARE := 0.30

const WAKE_HEALTH_PERCENT := 0.30
const WAKE_HOURS := 24
