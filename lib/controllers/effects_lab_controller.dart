//lib/controllers/effects_lab_controller.dart

import 'dart:math';

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/actions/reach_zone.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/widgets/battle_map/effects/blizzard_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/breath_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/death_cloud_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/drain_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/fireball_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/floating_text_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/heal_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/hex_area.dart';
import 'package:da_roller/widgets/battle_map/effects/ice_missile_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/inferno_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/lightning_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/map_effects_controller.dart';
import 'package:da_roller/widgets/battle_map/effects/projectile_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/slash_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/token_effects.dart';
import 'package:da_roller/widgets/battle_map/effects/walking_bomb_effects.dart';
import 'package:da_roller/widgets/battle_map/hex_layout.dart';

enum LabGroup {
  weapons('Зброя'),
  strikes('Удар'),
  areas('Площа'),
  states('Стан');

  final String label;

  const LabGroup(this.label);
}

// What the lab can show, with the token it is made against at first.
enum LabAction {
  arrow(
    LabGroup.weapons,
    'Стріла',
    'npc-1',
    ranges: (26, 52),
    projectile: ProjectileKind.arrow,
    dice: (1, 3),
  ),
  crossbowBolt(
    LabGroup.weapons,
    'Арбалетний болт',
    'npc-5',
    ranges: (30, 60),
    projectile: ProjectileKind.crossbowBolt,
    dice: (2, 1),
  ),
  throwingAxe(
    LabGroup.weapons,
    'Метальна сокира',
    'npc-4',
    ranges: (4, 8),
    projectile: ProjectileKind.throwingAxe,
    dice: (1, 2),
  ),
  javelin(
    LabGroup.weapons,
    'Дротик',
    'npc-1',
    ranges: (8, 16),
    projectile: ProjectileKind.javelin,
    dice: (1, 2),
  ),
  throwingKnife(
    LabGroup.weapons,
    'Метальний ніж',
    'npc-4',
    ranges: (6, 12),
    projectile: ProjectileKind.throwingKnife,
    dice: (1, 0),
  ),
  slash(LabGroup.weapons, 'Удар мечем', 'npc-4', dice: (2, 0)),

  fireball(LabGroup.strikes, 'Вогняна куля', 'npc-1', dice: (3, _magic)),
  iceMissile(LabGroup.strikes, 'Крижаний снаряд', 'npc-1', dice: (2, _magic)),
  lightning(LabGroup.strikes, 'Блискавка', 'npc-1', dice: (2, _magic)),
  chainLightning(
    LabGroup.strikes,
    'Ланцюгова блискавка',
    'npc-1',
    dice: (2, _magic),
  ),
  drainLife(
    LabGroup.strikes,
    'Висмоктування життя',
    'npc-1',
    dice: (1, _magic),
  ),

  flameBlast(LabGroup.areas, 'Вогняний шквал', 'npc-4', dice: (2, 1)),
  coneOfCold(LabGroup.areas, 'Конус холоду', 'npc-4', dice: (2, _magic)),
  inferno(LabGroup.areas, 'Пекло', 'npc-1', dice: (3, _magic)),

  // Three at once, to see where the device gives up.
  threeInfernos(LabGroup.areas, 'Пекло x3', 'npc-1', dice: (3, _magic)),
  blizzard(LabGroup.areas, 'Хуртовина', 'npc-1', dice: (2, _magic)),
  deathCloud(LabGroup.areas, 'Хмара смерті', 'npc-1', dice: (2, _magic)),

  walkingBomb(
    LabGroup.states,
    'Ходяча бомба',
    'npc-1',
    ranges: (10, 10),
    dice: (1, 1),
  ),
  virulentBomb(
    LabGroup.states,
    'Заразна ходяча бомба',
    'npc-1',
    ranges: (10, 10),
    dice: (2, _magic),
  ),
  forceField(LabGroup.states, 'Силове поле', 'hero'),
  heal(LabGroup.states, 'Зцілення', 'hero', dice: (3, 0));

  static const int _magic = 3;

  final LabGroup group;
  final String label;
  final String firstTarget;

  // The short and the long range in metres. Null for no limit in the lab.
  final (int, int)? ranges;
  final ProjectileKind? projectile;

  // How many dice it rolls and what it adds to them.
  final (int, int) dice;

  const LabAction(
    this.group,
    this.label,
    this.firstTarget, {
    this.ranges,
    this.projectile,
    this.dice = (0, 0),
  });

  List<ReachZone> get zones => [
    if (ranges case (final short, final long)) ...[
      ReachZone(ReachKind.attack, short),
      if (long > short) ReachZone(ReachKind.farAttack, long),
    ],
  ];

  // It makes sense on the hexagon of the hero.
  bool get canTargetHero => switch (this) {
    forceField ||
    heal ||
    inferno ||
    threeInfernos ||
    blizzard ||
    deathCloud => true,
    _ => false,
  };
}

typedef _Infection = ({InfectionEffect effect, bool isVirulent});

// A make-believe fight to try the effects in: who stands where, their Health
// and who is infected with a walking bomb. Nothing here gets into the game:
// nobody makes tests, and every hit does its full damage.
class EffectsLabController extends ChangeNotifier {
  static const String heroId = 'hero';
  static const int _bombRadius = 2;
  static const int _chainSteps = 5;
  static const int _stripLength = 4;

  final MapEffectsController effects;
  final Random _random;

  late List<BattleMapToken> _tokens = _start();
  final Map<String, _Infection> _infections = {};
  final Map<String, HitFlashEffect> _flashes = {};

  LabAction _action = LabAction.fireball;
  HexCell _target = const HexCell(14, 10);
  String _message = 'Вибери ефект або натисни на гекс.';

  // Whether the weapons miss.
  bool isMissing = false;

  EffectsLabController({required this.effects, Random? random})
    : _random = random ?? Random();

  List<BattleMapToken> get tokens => List.unmodifiable(_tokens);
  LabAction get action => _action;
  HexCell get target => _target;
  String get message => _message;

  BattleMapToken get hero => tokenById(heroId);

  BattleMapToken tokenById(String id) =>
      _tokens.firstWhere((token) => token.id == id);

  bool isInfected(String id) => _infections.containsKey(id);

  // How strongly the token shakes from a hit, from 1 to 0.
  double joltOf(String id) => _flashes[id]?.left ?? 0;

  double scaleOf(String id) => _infections[id]?.effect.scale ?? 1;

  static List<BattleMapToken> _start() => [
    const BattleMapToken(
      id: heroId,
      kind: BattleMapTokenKind.hero,
      sourceId: heroId,
      name: 'Маг',
      cell: HexCell(9, 10),
      health: 40,
      maxHealth: 40,
    ),
    for (final (index, cell) in const [
      HexCell(14, 10),
      HexCell(13, 8),
      HexCell(15, 12),
      HexCell(11, 11),
      HexCell(20, 8),
    ].indexed)
      BattleMapToken(
        id: 'npc-${index + 1}',
        kind: BattleMapTokenKind.npc,
        sourceId: 'npc',
        name: 'Генлок',
        number: index + 1,
        cell: cell,
        health: 28,
        maxHealth: 28,
      ),
  ];

  Iterable<BattleMapToken> get _living =>
      _tokens.where((token) => !token.isDefeated);

  Iterable<BattleMapToken> get _enemies =>
      _living.where((token) => token.id != heroId);

  Offset _placeOf(String id) => HexLayout.centerOf(tokenById(id).cell);

  int _roll((int, int) dice) {
    var total = dice.$2;
    for (var i = 0; i < dice.$1; i++) {
      total += 1 + _random.nextInt(6);
    }
    return total;
  }

  void reset() {
    effects.clear();
    _infections.clear();
    _flashes.clear();
    _tokens = _start();
    _message = 'Бій скинуто.';
    notifyListeners();
  }

  // Takes [action] and shows it at once on its first target, or on the
  // nearest enemy when that one is out of the fight.
  void choose(LabAction action) {
    _action = action;
    if (_enemies.isEmpty) reset();

    final first = tokenById(action.firstTarget);
    final target = first.isDefeated
        ? minBy(_enemies, (token) => token.cell.distanceTo(hero.cell))!
        : first;
    castAt(target.cell);
  }

  void repeat() => castAt(_target);

  // Moves a token to a free hexagon. What is on it goes with it.
  void move(String id, HexCell to) {
    final isFree = _living.every((token) => token.cell != to);
    if (!isFree || !BattleMap.contains(to)) return;

    if (tokenById(id).cell == _target) _target = to;
    _replace(tokenById(id).movedTo(to));
  }

  void castAt(HexCell cell) {
    _target = cell;
    final meters = BattleMap.metersBetween(hero.cell, cell);
    final victim = _living.firstWhereOrNull((token) => token.cell == cell);
    final longest = _action.ranges?.$2;

    _message = '${_action.label}: $meters м до цілі.';
    if (cell == hero.cell && !_action.canTargetHero) {
      _message = 'Вибери ціль на мапі.';
    } else if (longest != null && meters > longest) {
      _message =
          '${_action.label}: до цілі $meters м, а дальність лише $longest м.';
    } else {
      _play(cell, victim);
    }
    notifyListeners();
  }

  void _play(HexCell cell, BattleMapToken? victim) {
    final from = HexLayout.centerOf(hero.cell);
    final to = HexLayout.centerOf(cell);
    // Another action may be chosen before this one lands.
    final dice = _action.dice;
    void hitCell() => _hitAll([cell], dice);
    void strike() => isMissing ? _showMiss(to) : hitCell();

    if (_action.projectile case final projectile?) {
      final isHit = !isMissing;
      effects.play(
        ProjectileEffect(
          kind: projectile,
          from: from,
          to: to,
          isHit: isHit,
          onLand: isHit ? hitCell : () => _showMiss(to),
        ),
      );
      return;
    }

    switch (_action) {
      case LabAction.slash:
        effects.play(SlashEffect(at: to, isHit: !isMissing, onStrike: strike));
      case LabAction.fireball:
        effects.play(
          FireballEffect(
            from: from,
            to: to,
            onHit: () => _hitAll(HexArea.around(cell, 2), dice),
          ),
        );
      case LabAction.iceMissile:
        effects.play(IceMissileEffect(from: from, to: to, onHit: hitCell));
      case LabAction.lightning:
        effects.play(
          LightningEffect(from: from, targets: [to], onHit: (_) => hitCell()),
        );
      case LabAction.chainLightning:
        _chain(cell, from);
      case LabAction.drainLife:
        _drain(victim, from, to);
      case LabAction.flameBlast || LabAction.coneOfCold:
        _breathe(cell);
      case LabAction.inferno:
        _burn(cell);
      case LabAction.threeInfernos:
        for (final shift in const [-7, 0, 7]) {
          _burn(HexCell(cell.column + shift, cell.row));
        }
      case LabAction.blizzard:
        effects.play(
          BlizzardEffect(cell: cell, onHit: () => _freeze(cell, dice)),
        );
      case LabAction.deathCloud:
        effects.play(
          DeathCloudEffect(
            cell: cell,
            onHit: () => _hitAll(HexArea.around(cell, 2), dice),
          ),
        );
      case LabAction.walkingBomb || LabAction.virulentBomb:
        _plantBomb(victim, from);
      case LabAction.forceField:
        effects.play(
          ForceFieldEffect(
            at: victim == null ? () => to : () => _placeOf(victim.id),
          ),
        );
      case LabAction.heal:
        effects.play(
          HealEffect(
            at: to,
            onHeal: () {
              if (victim != null) _heal(victim.id, _roll(dice));
            },
          ),
        );
      case LabAction.arrow ||
          LabAction.crossbowBolt ||
          LabAction.throwingAxe ||
          LabAction.javelin ||
          LabAction.throwingKnife:
        // Shown as projectiles above.
        break;
    }
  }

  void _chain(HexCell cell, Offset from) {
    final cells = [
      cell,
      ..._enemies
          .map((token) => token.cell)
          .where(
            (other) => other != cell && other.distanceTo(cell) <= _chainSteps,
          )
          .take(5),
    ];
    final dice = _action.dice;

    effects.play(
      LightningEffect(
        from: from,
        targets: cells.map(HexLayout.centerOf).toList(),
        // The first target takes a die more.
        onHit: (index) =>
            _hitAll([cells[index]], index == 0 ? (dice.$1 + 1, dice.$2) : dice),
      ),
    );
  }

  void _drain(BattleMapToken? victim, Offset from, Offset to) {
    final amount = _roll(_action.dice);
    var hasHurt = false;

    effects.play(
      DrainEffect(
        from: to,
        to: from,
        onHit: () {
          if (victim != null) hasHurt = _hurt(victim.id, amount);
        },
        onFeed: () {
          if (hasHurt) _heal(heroId, amount);
        },
      ),
    );
  }

  void _breathe(HexCell cell) {
    final isCold = _action == LabAction.coneOfCold;
    final dice = _action.dice;

    effects.play(
      BreathEffect(
        kind: isCold ? BreathKind.cold : BreathKind.fire,
        from: hero.cell,
        cells: HexArea.strip(hero.cell, cell, _stripLength),
        onHit: (cell) {
          for (final id in _hitAll([cell], dice)) {
            _playOn(
              id,
              (at) => isCold
                  ? FrozenEffect(at: at, seconds: 3)
                  : BurningEffect(at: at, seconds: 1.6),
            );
          }
        },
      ),
    );
  }

  void _burn(HexCell cell) {
    final dice = _action.dice;
    late final InfernoEffect inferno;

    inferno = InfernoEffect(
      cell: cell,
      onHit: () {
        for (final id in _hitAll(HexArea.around(cell, 3), dice)) {
          // They burn on for a while when the column is gone.
          _playOn(
            id,
            (at) => BurningEffect(at: at, seconds: inferno.seconds + 1.2),
          );
        }
      },
    );
    effects.play(inferno);
  }

  void _freeze(HexCell cell, (int, int) dice) {
    for (final id in _hitAll(HexArea.around(cell, 2), dice)) {
      _playOn(id, (at) => FrozenEffect(at: at, seconds: 5));
    }
  }

  void _playOn(String id, MapEffect Function(Offset Function() at) create) {
    if (!tokenById(id).isDefeated) effects.play(create(() => _placeOf(id)));
  }

  // The first line free of other numbers over [at].
  int _lineAt(Offset at) => effects.effects
      .whereType<FloatingTextEffect>()
      .where((text) => text.covers(at))
      .fold(0, (line, text) => max(line, text.line + 1));

  void _showMiss(Offset at) => effects.play(
    FloatingTextEffect(at: at, text: 'Промах', fontSize: 20, line: _lineAt(at)),
  );

  // Rolls the damage for everyone on [cells] and tells whom it hit.
  List<String> _hitAll(Iterable<HexCell> cells, (int, int) dice) {
    final hit = [
      for (final token in _living)
        if (cells.contains(token.cell)) token.id,
    ];
    for (final id in hit) {
      _hurt(id, _roll(dice));
    }
    return hit;
  }

  // Tells whether it dealt the damage: a token out of the fight takes none.
  bool _hurt(String id, int amount, {bool isVenom = false}) {
    final infection = _infections[id];
    final token = tokenById(id);
    if (token.isDefeated || (infection?.effect.isSwelling ?? false)) {
      return false;
    }

    final at = _placeOf(id);
    final flash = HitFlashEffect(at: () => _placeOf(id));
    _flashes[id] = flash;
    effects
      ..play(flash)
      ..play(
        FloatingTextEffect.damage(at: at, amount: amount, line: _lineAt(at)),
      );

    // The hero stays, or there would be nobody to go on.
    final least = id == heroId ? 1 : 0;
    final health = max(least, token.health! - amount);
    final isDead = health == 0;

    if (isDead && infection != null) {
      final bursts =
          !infection.effect.isSecondary && (isVenom || infection.isVirulent);
      if (bursts) {
        // It dies with the burst.
        infection.effect.swell();
        _message = isVenom
            ? "Шкода від закляття знизила Здоров'я до 0: ціль вибухає."
            : 'Заразна бомба вибухає за будь-якої смерті цілі.';
        notifyListeners();
        return true;
      }

      _infections.remove(id)!.effect.stop();
      _message = infection.effect.isSecondary
          ? 'Вторинна ціль загинула: вона не вибухає.'
          : 'Ціль убила не бомба, тому звичайна Ходяча бомба не вибухає.';
    }
    _replace(token.withHealthChangedBy(health - token.health!)!);
    return true;
  }

  void _heal(String id, int amount) {
    final token = tokenById(id);
    if (token.isDefeated) return;

    final at = _placeOf(id);
    effects.play(
      FloatingTextEffect.healing(at: at, amount: amount, line: _lineAt(at)),
    );
    _replace(token.withHealthChangedBy(amount)!);
  }

  void _plantBomb(BattleMapToken? victim, Offset from) {
    if (victim == null) {
      _message = 'Бомбу накладають на істоту: вибери токен.';
      return;
    }

    final id = victim.id;
    final isVirulent = _action == LabAction.virulentBomb;
    final amount = _roll(_action.dice);
    _message = 'Отрута летить до цілі.';
    effects.play(
      VenomEffect(
        from: from,
        to: () => _placeOf(id),
        onHit: () {
          if (tokenById(id).isDefeated) return;

          _infect(id, isVirulent: isVirulent);
          _message =
              'Ціль заражена: початкова шкода $amount. '
              'На початку ходу вона проходить тест.';
          _hurt(id, amount, isVenom: true);
        },
      ),
    );
  }

  void _infect(String id, {bool isVirulent = false, bool isSecondary = false}) {
    final old = _infections[id]?.effect;
    if (old != null && old.isSwelling) return;

    old?.stop();
    final effect = InfectionEffect(
      at: () => _placeOf(id),
      lostHealth: () {
        final token = tokenById(id);
        return 1 - token.health! / token.maxHealth!;
      },
      isSecondary: isSecondary,
      burstRadius: _bombRadius,
      cell: () => tokenById(id).cell,
      onBurst: () => _burst(id),
    );
    _infections[id] = (effect: effect, isVirulent: isVirulent);
    effects.play(effect);
  }

  void _burst(String id) {
    final infection = _infections.remove(id);
    if (infection == null) return;

    final token = tokenById(id);
    final isVirulent = infection.isVirulent;
    _replace(token.withHealthChangedBy(-token.health!)!);
    effects.play(
      BloodBurstEffect(
        at: _placeOf(id),
        radius: _bombRadius,
        isVirulent: isVirulent,
      ),
    );

    final hit = _hitAll(HexArea.around(token.cell, _bombRadius), const (2, 0));
    if (isVirulent) {
      for (final id in hit) {
        if (!tokenById(id).isDefeated && !isInfected(id)) {
          _infect(id, isSecondary: true);
        }
      }
    }
    _message =
        'Вибух радіусом 4 м. Зачеплено цілей: ${hit.length}.'
        '${isVirulent && hit.isNotEmpty ? ' Ті, хто вижив, заражені.' : ''}';
    notifyListeners();
  }

  // The start of the turn of everyone infected: they all pass their test or
  // all fail it.
  void takeInfectedTurn({required bool isPassed}) {
    final ids = [
      for (final MapEntry(:key, :value) in _infections.entries)
        if (!value.effect.isSwelling) key,
    ];
    if (ids.isEmpty) {
      _message = 'Ніхто не заражений. Спершу наклади ходячу бомбу.';
      notifyListeners();
      return;
    }

    _message = isPassed
        ? 'Тест пройдено: отрута виходить, закляття припиняється.'
        : 'Тест провалено: отрута завдає шкоди.';
    for (final id in ids) {
      if (isPassed) {
        _infections.remove(id)!.effect.cure();
      } else {
        final isSecondary = _infections[id]!.effect.isSecondary;
        _hurt(
          id,
          _roll(isSecondary ? const (1, LabAction._magic) : const (1, 1)),
          isVenom: true,
        );
      }
    }
    notifyListeners();
  }

  void _replace(BattleMapToken changed) {
    _tokens = [
      for (final token in _tokens) token.id == changed.id ? changed : token,
    ];
    notifyListeners();
  }
}
