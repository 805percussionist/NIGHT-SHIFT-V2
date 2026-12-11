"""Analytical sensitivity model, not a gameplay simulator."""
import csv
from pathlib import Path
ROOT = Path(__file__).parent
def load(name):
    with (ROOT / name).open() as f:
        return list(csv.DictReader(f))
def dps(damage, interval, armor, accuracy):
    if damage < 0 or interval <= 0 or armor < 0 or not 0 <= accuracy <= 1:
        raise ValueError("invalid combat parameters")
    return damage * 100 / (100 + armor) * accuracy / interval
def main():
    for t in load("towers.csv"):
        for e in load("enemies.csv"):
            for speed_factor in (0.8, 1, 1.2):
                exposure = 20 / (float(e["speed_m_s"]) * speed_factor)
                power = dps(float(t["damage_hp"]), float(t["interval_s"]), float(e["armor"]), float(t["accuracy"]))
                print(t["id"], e["id"], speed_factor, round(power * exposure / float(e["hp"]), 3))
if __name__ == "__main__":
    main()
