"""Deterministic, offline first-lane comparison. Not the Godot wave controller."""
from dataclasses import dataclass
import argparse
import json
import math
import random

from balance import dps, load

DT = 0.05
ENTRY_M, GATE_M = 32, 3  # Distances inward from village center, along -Z.
WAVES = {
    "walkers": ("walker",) * 10,
    "mixed": ("walker", "runner", "walker", "runner", "armored") * 2,
}
OPENINGS = {
    "double_repeater": (("repeater", 19, -4.4), ("repeater", 10, 4.4)),
    "mixed": (("precision", 19, -4.4), ("repeater", 10, 4.4)),
}
PADS = {(19, -4.4), (19, 4.4), (10, -4.4), (10, 4.4)}


@dataclass
class Foe:
    hp: float
    armor: float
    speed: float
    reward: int
    z: float = ENTRY_M


def simulate(layout, wave, *, seed, budget_cr=150, speed_factor=1.0):
    if wave not in WAVES or isinstance(budget_cr, bool) or not isinstance(budget_cr, int) or budget_cr < 0:
        raise ValueError("Unknown wave or invalid integer budget")
    if not math.isfinite(speed_factor) or speed_factor <= 0:
        raise ValueError("Speed factor must be finite and positive")
    enemies = {r["id"]: r for r in load("enemies.csv")}
    towers = {r["id"]: r for r in load("towers.csv")}
    occupied, guns, spent = set(), [], 0
    for name, z, x in layout:
        if name not in ("repeater", "precision") or (z, x) not in PADS or (z, x) in occupied:
            raise ValueError("Unknown, unsupported or occupied pad/tower")
        occupied.add((z, x))
        stats = towers[name]
        spent += int(stats["price_cr"])
        guns.append((float(stats["damage_hp"]), float(stats["accuracy"]), float(stats["range_m"]),
                     max(1, round(float(stats["interval_s"]) / DT)), z, x))
    if spent > budget_cr:
        raise ValueError("Opening purchase exceeds available credits")

    rng = random.Random(seed)
    queue = []
    for i, kind in enumerate(WAVES[wave]):
        stats = enemies[kind]
        speed = float(stats["speed_m_s"]) * speed_factor
        tick = round((i * 1.30 + rng.uniform(0, .20)) / DT)
        queue.append((tick, Foe(float(stats["hp"]), float(stats["armor"]), speed, int(stats["reward_cr"]))))
    alive, cooldown = [], [0] * len(guns)
    killed = leaked = reward = spawn = 0
    max_flight = max((ENTRY_M - GATE_M) / foe.speed for _, foe in queue)
    end_tick = queue[-1][0] + math.ceil(max_flight / DT) + 3
    if end_tick > 200_000:
        raise ValueError("Simulation duration exceeds the bounded probe")
    for tick in range(end_tick + 1):
        while spawn < len(queue) and tick == queue[spawn][0]:
            alive.append(queue[spawn][1])
            spawn += 1
        for n, (damage, accuracy, radius, interval, z, x) in enumerate(guns):
            if tick < cooldown[n]:
                continue
            targets = [f for f in alive if math.hypot(x, f.z - z) <= radius]
            if targets:
                target = min(targets, key=lambda f: f.z)
                target.hp -= dps(damage, 1.0, target.armor, accuracy)
                cooldown[n] = tick + interval
                if target.hp <= 0:
                    alive.remove(target)
                    killed += 1
                    reward += target.reward
        survivors = []
        for foe in alive:
            foe.z -= foe.speed * DT
            if foe.z <= GATE_M:
                leaked += 1
            else:
                survivors.append(foe)
        alive = survivors
        if spawn == len(queue) and not alive:
            break
    if alive or spawn != len(queue):
        raise RuntimeError("Probe did not resolve its complete spawn queue")
    return dict(wave=wave, seed=seed, speed_factor=speed_factor, spawned=spawn, killed=killed,
                leaked=leaked, budget_cr=budget_cr, spent_cr=spent, reward_cr=reward,
                closing_cr=budget_cr - spent + reward, duration_s=round((tick + 1) * DT, 2))


def compare(seed):
    return [dict(opening=name, **simulate(layout, wave, seed=seed, speed_factor=speed))
            for wave in WAVES for speed in (1.0, 1.2) for name, layout in OPENINGS.items()]


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--seed", type=int, default=42)
    print(json.dumps(compare(parser.parse_args().seed), indent=2))
