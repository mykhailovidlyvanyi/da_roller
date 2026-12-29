//lib/theme/app_colors.dart

import 'package:material_ui/material_ui.dart';

/// The app's shared colors, named by what they mean rather than by hue.
abstract final class AppColors {
  // Surfaces, from the darkest to the lightest.

  /// Screen background behind everything.
  static const background = Color(0xFF181818);

  /// Cards and sections laid on the background.
  static const surface = Color(0xFF242424);

  /// Dialogs, menus and input fields that sit above a card.
  static const surfaceRaised = Color(0xFF2A2A2A);

  /// Thin separators between rows inside a card.
  static const divider = Color(0xFF303030);

  /// Outline of cards and sections.
  static const border = Color(0xFF383838);

  /// Dimming layer over the screen behind a panel or dialog.
  static const scrim = Colors.black;

  /// Round backdrop behind a small button laid over a picture.
  static const overlay = Colors.black54;

  // Foreground levels for text, icons and outlines on dark surfaces.

  /// Main text and icons.
  static const foreground = Colors.white;

  /// Body text that is less prominent than the main white text.
  static const secondary = Colors.white70;

  /// Labels, captions and the focused outline of a field.
  static const muted = Colors.white54;

  /// Hints, placeholders and values that are not in effect.
  static const faint = Colors.white38;

  /// Disabled controls and the resting outline of a field.
  static const disabled = Colors.white24;

  /// Hairline borders and subtle fills.
  static const hairline = Colors.white12;

  // Statuses.

  /// Errors, shortages and destructive actions.
  static const error = Colors.redAccent;

  /// Something still to do or worth a look before going on.
  static const warning = Colors.orange;

  /// A finished step or a saved result.
  static const success = Color(0xFF66BB6A);

  // Interaction.

  /// Buttons and controls that save, add, confirm or equip, and tappable
  /// values.
  static const action = Colors.greenAccent;

  /// Marks drawn on top of an [action] fill, like a checkbox tick.
  static const onAction = Colors.black;

  /// A button that takes back an earlier action, like unequipping.
  static const actionUndo = Colors.orangeAccent;

  /// A chosen menu item, an active filter or a known language.
  static const selected = Colors.greenAccent;

  /// The item under the pointer that a tap will roll.
  static const hover = Colors.amberAccent;

  // Combat.

  /// Health and its recovery.
  static const health = Colors.greenAccent;

  /// Bonus Health next to [health] on a bar.
  static const bonusHealth = Color(0xFF00963F);

  /// Mana and its recovery.
  static const mana = Colors.lightBlueAccent;

  /// Bonus Mana next to [mana] on a bar.
  static const bonusMana = Color(0xFF2962FF);

  /// The major action left in the turn, on a bar.
  static const majorAction = Color(0xFFC0C0C0);

  /// The minor action left in the turn and the rest of a move, on a bar.
  static const minorAction = Color(0xFF7D868F);

  /// What is lost or spent on a bar.
  static const statusLost = Colors.black;

  /// Flash of what a bar has just lost.
  static const statusHit = Color(0xFFFF6A3D);

  // The iron and bronze frame of the status card.

  static const frameIronLight = Color(0xFF45403B);
  static const frameIron = Color(0xFF2B2724);

  /// The bottom of the frame and the empty groove of a bar.
  static const frameGroove = Color(0xFF1B1816);

  static const frameBronzeLight = Color(0xFFE8C78A);
  static const frameBronze = Color(0xFF9A7440);
  static const frameBronzeDark = Color(0xFF4E381D);

  /// The dying state and its rounds.
  static const dying = Colors.redAccent;

  /// Card behind the dying rounds.
  static const dyingSurface = Color(0xFF2A1F1F);

  /// The attack roll button of a weapon.
  static const attackRoll = Colors.orangeAccent;

  /// The damage roll button of a weapon.
  static const damageRoll = Colors.redAccent;

  // Dice results.

  /// The dragon die.
  static const diceDragon = Colors.orangeAccent;

  /// Sum of the dice before modifiers.
  static const diceSum = Colors.cyanAccent;

  /// A modifier added to the dice.
  static const diceModifier = Colors.greenAccent;

  /// Final result of a roll.
  static const diceTotal = Colors.amberAccent;

  /// Stunts and their stunt point costs.
  static const stunt = Colors.amberAccent;

  /// A magic mishap: its block on the dice panel and the outline of its
  /// panel.
  static const mishap = Colors.redAccent;

  /// Panel of a magic mishap: a raised surface with a slight red tint.
  static const mishapSurface = Color(0xFF302626);

  // Roll history.

  /// Name of another player's character in the roll history.
  static const otherPlayer = Colors.lightBlueAccent;

  // Battle map.

  /// Outline of the hexagons.
  static const mapGrid = Colors.white12;

  /// An NPC on the map and the zone NPCs appear in.
  static const mapNpc = Color(0xFFC62828);

  // A token with no Health left.
  static const mapDefeated = Color(0xFF616161);

  /// The zone heroes appear in.
  static const mapHeroZone = Color(0xFF1E88E5);

  /// The way of a token within a Move, a minor action.
  static const mapMove = Colors.greenAccent;

  /// The way further than a Move, as far as a Run goes: a major action.
  static const mapRun = Colors.lightBlueAccent;

  /// The way further than any one action goes, or to where a token cannot
  /// stand.
  static const mapTooFar = Colors.redAccent;

  /// The hexagons an action reaches from the hero, brighter for the nearer
  /// range. Where the hero gets to on the way is in [mapMove], where the
  /// action cannot be made in [mapTooFar].
  static const mapReach = Colors.white;

  /// The hexagons a helpful action reaches, such as a healing spell. Bluer
  /// than [mapRun], so the two are not mixed up.
  static const mapSupport = Color(0xFF8C9EFF);

  /// Ring around the token chosen on the map.
  static const mapActive = Colors.amberAccent;

  /// The same for the game master, by the side of the token: the hues of the
  /// zones [mapNpc] and [mapHeroZone], lighter to stand out on the tokens.
  static const mapActiveNpc = Color(0xFFFF6B6B);
  static const mapActiveHero = Color(0xFF82C4FF);

  /// The mark of the token the game master acts against.
  static const mapTarget = Colors.redAccent;

  /// The mark of the other targets of a spell that has a main one, which is in
  /// [mapTarget].
  static const mapSecondaryTarget = Colors.amberAccent;

  /// Heroes on the map, one color each. None is close to [mapNpc].
  static const mapHeroes = [
    Color(0xFF1E88E5),
    Color(0xFF2E7D32),
    Color(0xFF8E24AA),
    Color(0xFF00838F),
    Color(0xFFB26A00),
    Color(0xFF5C6BC0),
    Color(0xFF6D4C41),
    Color(0xFF546E7A),
  ];

  // Attributes.

  /// A value or focus the character has just gained.
  static const added = Colors.greenAccent;

  /// Flash of a value or focus that is being taken away.
  static const removed = Colors.redAccent;

  /// A number that something in effect raised or lowered by [change].
  static Color ofChange(int change) => change > 0
      ? added
      : change < 0
      ? removed
      : foreground;

  /// Outline of an attribute card while its roll is running.
  static const rolling = Colors.amberAccent;

  /// Fill of an attribute card while its roll is running.
  static const rollingSurface = Color(0xFF493D24);

  /// What a hero is asked to roll for a test against them pulses in it.
  static const testRequest = Colors.cyanAccent;

  // Progression.

  /// A talent the character can take now.
  static const gainable = Colors.greenAccent;

  /// A talent requirement the character meets.
  static const requirementMet = Colors.greenAccent;

  /// A talent requirement the character does not meet.
  static const requirementMissing = Colors.redAccent;

  /// Points still to spend on level up.
  static const levelUpPoints = Colors.amberAccent;

  /// A focus chosen on level up.
  static const levelUpSelection = Colors.amberAccent;

  /// Trophy and headline of a celebration.
  static const celebration = Colors.amberAccent;

  // Dice skins screen.

  /// The chosen skin set and the button that applies it.
  static const skinAccent = Color(0xFFF5F2EA);
}
