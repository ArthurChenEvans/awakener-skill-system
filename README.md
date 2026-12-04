# awakener-skill-system

A design/doc repo for an awakener skill system idea to use for games, websites, and bots. The first target is a Discord bot.

Skills are learned by doing (Kumo desu ga, Slime Isekai, The Tutorial Is Too Hard style), stats (Strength, Endurance, Focus, Will) are bought with coins and gate skills, which are learned by doing, see [docs/stats.md](docs/stats.md), and powers come from the [Superpower Wiki](https://powerlisting.fandom.com/) (content is CC BY-SA).

## Docs

- [docs/erd.md](docs/erd.md): database schema (wiki tables plus core game tables, one SQLite file)
- [docs/user-requirements.md](docs/user-requirements.md): user stories and acceptance criteria for the Discord bot
- [docs/combat.md](docs/combat.md): 1v1 combat v2, the Strike/Guard/Spell triangle, loadout, conditions, strain and sim results
- [docs/body-damage-recovery.md](docs/body-damage-recovery.md): body parts, damage types, severity, recovery, strain instead of mana, tiers and hit resolution

- [docs/decisions.md](docs/decisions.md): decisions made along the way (two prefixes, collector rules, dropped ideas)

## Scripts

- [scripts/fetch_powers.py](scripts/fetch_powers.py): downloads every Superpower Wiki article as wikitext through the MediaWiki API, resumable, standard library only

```bash
python3 scripts/fetch_powers.py --out pages
```
- `scripts/sim/`: combat balance sims (see its README)
