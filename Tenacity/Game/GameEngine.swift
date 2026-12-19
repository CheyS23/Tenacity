import Foundation

/// Something that happened in the game this second, for the commentator to call.
struct GameEvent {
    let kind: LineKind
    var priority: SpeechPriority = .normal
    var values: [String: String] = [:]
}

struct SprintState {
    let duration: Double
    var remaining: Double
    let targetSpeed: Double
    /// Distance when timing began, a few seconds in so the runner can react to the call.
    var measuredFrom: Double?
    var calledHalfway = false
    var calledCountdown = false
    var calledBehind = false
    /// False while the warning sounds and the call are being heard. The clock
    /// starts when the call is over, so "20 seconds" means 20 seconds from then.
    var started = false
    /// Seconds spent waiting for the call.
    var waited = 0.0

    /// The runner has heard the warning by the time the clock starts, so this is short.
    static let reactionTime = 2.0
    /// If the call never finishes (the commentator is muted, or cut off), the
    /// clock starts by itself after this long.
    static let longestWait = 25.0
}

/// Something the runner can buy with loot to hold the chaser off for a while.
enum PowerUp: String {
    /// The chaser moves at half speed.
    case slow
    /// The chaser stops completely.
    case freeze

    /// How long one lasts, and how long with the premium upgrade.
    static let standardDuration = 15.0
    static let premiumDuration = 60.0
    /// After one ends, neither can be bought again for this long.
    static let cooldown = 180.0
    /// Demo runs are short, so they recharge faster.
    static let demoCooldown = 45.0

    var cost: Int {
        switch self {
        case .slow: return 25
        case .freeze: return 50
        }
    }
}

/// The game rules. Feed it the runner's speed and distance once a second and it
/// returns what happened: the chaser closing in, loot collected, sprint challenges,
/// story beats. It knows nothing about GPS, audio or screens.
///
/// Everything is measured against the runner's own typical pace (`baseline`), so the
/// game is as hard for a 4:30/km runner as for a 7:30/km one.
struct GameEngine {
    static let maxGap = 100.0
    static let maxMultiplier = 5

    let goal: Double
    /// Demo runs pack events closer together.
    let lively: Bool
    /// True while the runner is on a climb: no sprint starts until it is over.
    var holdSprints = false
    /// How much further apart sprints come, e.g. 1.5 in hot weather.
    var sprintSpacing = 1.0

    private(set) var elapsed: Double = 0
    private(set) var distance: Double = 0
    /// Meters between the runner and the chaser.
    private(set) var gap: Double = 60
    private(set) var loot = 0
    private(set) var multiplier = 1
    private(set) var caughtCount = 0
    private(set) var sprintsWon = 0
    private(set) var sprintsTotal = 0
    private(set) var sprint: SprintState?
    private(set) var finished = false
    /// The runner's typical speed in m/s, learned as they go.
    private(set) var baseline: Double = 0
    /// The power-up holding the chaser off right now, and how long it has left.
    private(set) var activePower: PowerUp?
    private(set) var powerRemaining: Double = 0
    /// How long a power-up lasts in this run.
    let powerDuration: Double
    /// Seconds until a power-up can be bought again.
    private(set) var powerCooldown: Double = 0

    private enum Zone: Int { case critical, close, near, mid, far }

    private var movingTime: Double = 0
    private var movingDistance: Double = 0
    private var sampleTime: Double = 0
    private var zone = Zone.mid
    private var wasThreatened = false
    private var lastChaserCall: Double = -100
    private var lastNearCall: Double = -100
    private var lastPullCall: Double = -100
    /// The smallest the gap has been since the chaser got close, to notice the
    /// runner pulling away again.
    private var closestGap = Double.infinity
    private var graceUntil: Double = 0
    private var recoveryUntil: Double = 0
    private var nextSprintAt: Double

    /// The sprint call has been heard: the clock starts now.
    mutating func startSprintClock() {
        guard sprint != nil, sprint?.started == false else { return }
        sprint?.started = true
    }

    /// Puts the first sprint off, e.g. to warm up properly in the cold.
    mutating func delayFirstSprint(by seconds: Double) { nextSprintAt += seconds }
    private var nextLootAt: Double = 50
    private var nextMilestoneAt: Double
    private let milestoneStep: Double
    private var storyIndex = 0
    private var calledFinalStretch = false
    private var steadyTime: Double = 0
    private var slackTime: Double = 0
    private var fastTime: Double = 0
    private var slowTime: Double = 0
    private var lastPaceCall: Double = -100

    init(goal: Double, lively: Bool, powerDuration: Double = PowerUp.standardDuration) {
        self.goal = goal
        self.lively = lively
        self.powerDuration = powerDuration
        nextSprintAt = lively ? 35 : 110
        let unit = Units.metersPerUnit
        milestoneStep = goal >= unit * 5 ? unit : unit / 2
        nextMilestoneAt = milestoneStep
    }

    var isWarmedUp: Bool { movingTime >= (lively ? 12 : 40) }
    var progress: Double { goal > 0 ? min(1, distance / goal) : 0 }

    mutating func tick(dt: Double, speed: Double, distance newDistance: Double) -> [GameEvent] {
        guard !finished, dt > 0 else { return [] }
        var events: [GameEvent] = []
        distance = max(distance, newDistance)
        elapsed += dt

        updateBaseline(dt: dt, speed: speed)
        collectLoot()

        if isWarmedUp {
            updateSprint(dt: dt, speed: speed, events: &events)
            updateChaser(dt: dt, speed: speed, events: &events)
            updatePower(dt: dt, events: &events)
            updateMultiplier(dt: dt, speed: speed, events: &events)
            updatePaceCalls(dt: dt, speed: speed, events: &events)
        }
        updateProgress(events: &events)
        return events
    }

    // MARK: Power-ups

    func canBuy(_ power: PowerUp, free: Bool = false) -> Bool {
        !finished && isWarmedUp && activePower == nil && powerCooldown <= 0 && (free || loot >= power.cost)
    }

    /// Spends loot to slow or stop the chaser. Returns false if it can't be bought
    /// right now (not enough loot, one is already running, or they are recharging).
    /// A free use (the day's supply) costs no loot but still starts the recharge.
    mutating func buy(_ power: PowerUp, free: Bool = false) -> Bool {
        guard canBuy(power, free: free) else { return false }
        if !free { loot -= power.cost }
        activePower = power
        powerRemaining = powerDuration
        return true
    }

    private mutating func updatePower(dt: Double, events: inout [GameEvent]) {
        guard activePower != nil else {
            powerCooldown = max(0, powerCooldown - dt)
            return
        }
        powerRemaining -= dt
        if powerRemaining <= 0 {
            activePower = nil
            powerRemaining = 0
            powerCooldown = lively ? PowerUp.demoCooldown : PowerUp.cooldown
            events.append(GameEvent(kind: .powerEnd))
        }
    }

    // MARK: Rules

    private mutating func updateBaseline(dt: Double, speed: Double) {
        guard speed > 0.8, sprint == nil else { return }
        if !isWarmedUp {
            movingTime += dt
            // Skip the first seconds, while the runner is still getting up to
            // speed, so the baseline isn't dragged down by the standing start.
            guard movingTime > (lively ? 4 : 10) else { return }
            sampleTime += dt
            movingDistance += speed * dt
            baseline = max(1.0, movingDistance / sampleTime)
        } else {
            // Drifts toward the current pace over a couple of minutes.
            baseline += (speed - baseline) * min(1, dt / 120)
            baseline = max(1.0, baseline)
        }
    }

    private mutating func collectLoot() {
        while distance >= nextLootAt {
            loot += multiplier
            nextLootAt += 50
        }
    }

    private mutating func updateChaser(dt: Double, speed: Double, events: inout [GameEvent]) {
        var factor = 0.96
        if sprint != nil {
            factor = 1.06
        } else if elapsed < recoveryUntil {
            factor = 0.85
        }
        var chaserSpeed = baseline * factor
        if elapsed < graceUntil { chaserSpeed = min(chaserSpeed, speed) }
        switch activePower {
        case .slow: chaserSpeed *= 0.5
        case .freeze: chaserSpeed = 0
        case nil: break
        }
        gap = min(Self.maxGap, gap + (speed - chaserSpeed) * dt)

        if gap <= 0 {
            caughtCount += 1
            loot -= loot / 4
            multiplier = 1
            steadyTime = 0
            gap = 45
            graceUntil = elapsed + 20
            zone = .mid
            wasThreatened = false
            closestGap = .infinity
            sprint = nil
            nextSprintAt = max(nextSprintAt, elapsed + (lively ? 30 : 60))
            events.append(GameEvent(kind: .caught, priority: .high))
            return
        }

        if gap < 10 {
            if zone != .critical {
                zone = .critical
                wasThreatened = true
                lastChaserCall = elapsed
                events.append(GameEvent(kind: .chaserCritical, priority: .high))
            }
        } else if gap < 25 {
            if zone.rawValue > Zone.close.rawValue {
                zone = .close
                wasThreatened = true
                lastChaserCall = elapsed
                events.append(GameEvent(kind: .chaserClose, priority: .high))
            } else if zone == .critical && gap > 15 {
                zone = .close
            }
        } else if gap > 70 {
            if wasThreatened {
                wasThreatened = false
                events.append(GameEvent(kind: .chaserLost))
            }
            zone = .far
        } else if gap > 50 {
            if zone.rawValue < Zone.mid.rawValue { zone = .mid }
        } else if gap < 40, zone.rawValue > Zone.near.rawValue {
            // It has started to gain: say so early, while it is easy to fix.
            zone = .near
            if activePower == nil, elapsed - lastNearCall > 40 {
                lastNearCall = elapsed
                events.append(GameEvent(kind: .chaserNear))
            }
        } else if gap > 35, zone.rawValue < Zone.near.rawValue {
            zone = .near
        }

        guard zone.rawValue <= Zone.close.rawValue else {
            closestGap = .infinity
            return
        }
        // The runner has answered: the gap is opening again. Say so, so the
        // effort is felt, and hold the next warning back a moment.
        closestGap = min(closestGap, gap)
        if activePower == nil, sprint == nil, gap >= closestGap + 6, elapsed - lastPullCall > 12 {
            closestGap = gap
            lastPullCall = elapsed
            lastChaserCall = elapsed
            events.append(GameEvent(kind: .pullAway, priority: .high))
            return
        }
        // Still in trouble: keep the pressure on, more often the closer it gets.
        let reminderGap: Double = zone == .critical ? 6 : 10
        if elapsed - lastChaserCall > reminderGap {
            lastChaserCall = elapsed
            events.append(GameEvent(kind: zone == .critical ? .chaserCritical : .chaserClose, priority: .high))
        }
    }

    private mutating func updateMultiplier(dt: Double, speed: Double, events: inout [GameEvent]) {
        if speed >= baseline * 0.95 {
            steadyTime += dt
            slackTime = 0
        } else if speed < baseline * 0.8 {
            slackTime += dt
        } else {
            slackTime = 0
        }

        if steadyTime >= (lively ? 25 : 60) {
            steadyTime = 0
            if multiplier < Self.maxMultiplier {
                multiplier += 1
                events.append(GameEvent(kind: .multiplierUp, priority: .low))
            }
        }
        if slackTime >= 20 {
            slackTime = 0
            steadyTime = 0
            if multiplier > 1 {
                multiplier = 1
                events.append(GameEvent(kind: .multiplierLost, priority: .low))
            }
        }
    }

    private mutating func updateSprint(dt: Double, speed: Double, events: inout [GameEvent]) {
        if var current = sprint {
            guard current.started else {
                current.waited += dt
                if current.waited >= SprintState.longestWait { current.started = true }
                sprint = current
                return
            }
            current.remaining -= dt
            let run = current.duration - current.remaining
            if current.measuredFrom == nil && run >= SprintState.reactionTime {
                current.measuredFrom = distance
            }
            // Not sprinting hard enough: say so while there is still time to fix it.
            let behind = speed < current.targetSpeed
            if !current.calledBehind && behind && run >= SprintState.reactionTime + 2 && current.remaining > 12 {
                current.calledBehind = true
                events.append(GameEvent(kind: .sprintBehind, priority: .high))
            }
            if !current.calledHalfway && current.remaining <= current.duration / 2 {
                current.calledHalfway = true
                events.append(GameEvent(kind: behind ? .sprintBehind : .sprintMid, priority: behind ? .high : .normal))
            }
            // Count the last five seconds out loud.
            if !current.calledCountdown && current.remaining <= 5.5 && current.remaining > 2 {
                current.calledCountdown = true
                events.append(GameEvent(kind: .sprintCountdown, priority: .high))
            }
            guard current.remaining <= 0 else {
                sprint = current
                return
            }

            sprint = nil
            recoveryUntil = elapsed + 30
            nextSprintAt = elapsed + (lively ? Double.random(in: 40...60) : Double.random(in: 150...240)) * sprintSpacing
            let measuredTime = max(1, current.duration - SprintState.reactionTime)
            let average = (distance - (current.measuredFrom ?? distance)) / measuredTime
            if average >= current.targetSpeed {
                sprintsWon += 1
                let bonus = 10 * multiplier
                loot += bonus
                gap = min(Self.maxGap, gap + 20)
                events.append(GameEvent(kind: .sprintWin, priority: .high, values: ["bonus": "\(bonus)"]))
            } else {
                gap = min(gap, max(8, gap - 20))
                events.append(GameEvent(kind: .sprintFail, priority: .high))
            }
        } else if elapsed >= nextSprintAt, elapsed >= graceUntil, !holdSprints, goal - distance > 200 {
            let duration = 20.0
            sprintsTotal += 1
            sprint = SprintState(duration: duration, remaining: duration, targetSpeed: baseline * 1.1)
            events.append(GameEvent(kind: .sprintStart, priority: .high, values: ["seconds": "\(Int(duration))"]))
        }
    }

    private mutating func updatePaceCalls(dt: Double, speed: Double, events: inout [GameEvent]) {
        // No pace talk during a sprint, just after one, or just after being caught.
        guard sprint == nil, elapsed >= recoveryUntil, elapsed >= graceUntil else {
            fastTime = 0
            slowTime = 0
            return
        }
        fastTime = speed > baseline * 1.1 ? fastTime + dt : 0
        slowTime = (speed < baseline * 0.87 && speed > 0.3) ? slowTime + dt : 0

        let hold: Double = lively ? 6 : 12
        let cooldown: Double = lively ? 25 : 70
        guard elapsed - lastPaceCall > cooldown else { return }
        if fastTime >= hold {
            fastTime = 0
            lastPaceCall = elapsed
            events.append(GameEvent(kind: .paceUp))
        } else if slowTime >= hold {
            slowTime = 0
            lastPaceCall = elapsed
            events.append(GameEvent(kind: .paceDown))
        }
    }

    private mutating func updateProgress(events: inout [GameEvent]) {
        if distance >= goal {
            finished = true
            sprint = nil
            events.append(GameEvent(kind: .finish, priority: .high))
            return
        }

        let fraction = distance / goal
        var toldStory = false
        if !calledFinalStretch && fraction >= 0.9 {
            calledFinalStretch = true
            toldStory = true
            events.append(GameEvent(kind: .finalStretch, priority: .high))
        } else {
            let beats: [(Double, LineKind)] = [(0.25, .storyQuarter), (0.5, .storyHalf), (0.75, .storyThreeQuarter)]
            if storyIndex < beats.count && fraction >= beats[storyIndex].0 {
                events.append(GameEvent(kind: beats[storyIndex].1))
                storyIndex += 1
                toldStory = true
            }
        }

        var passedMilestone = false
        while distance >= nextMilestoneAt {
            nextMilestoneAt += milestoneStep
            passedMilestone = true
        }
        if passedMilestone && !toldStory && !calledFinalStretch {
            events.append(GameEvent(kind: .milestone))
        }
    }
}
