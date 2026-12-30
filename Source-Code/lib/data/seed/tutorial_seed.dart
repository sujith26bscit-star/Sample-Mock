import '../../core/constants/app_constants.dart';
import '../models/repair_tutorial.dart';

abstract final class TutorialSeedData {
  static const List<RepairTutorial> tutorials = [
    RepairTutorial(
      id: 'tut-mobile-care',
      topicId: 'mobile',
      title: 'Mobile Care & Diagnostics 101',
      subtitle: 'Protect batteries, clean ports safely, and spot early hardware faults.',
      difficulty: RepairDifficulty.easy,
      toolsCovered: ['Wooden pick', 'Anti-static brush', 'Microfiber cloth'],
      lessons: [
        TutorialLesson(
          id: 'm1',
          title: 'Safe Port & Speaker Inspection',
          summary: 'Inspect USB-C/Lightning connectors with bright light before cleaning.',
          durationMinutes: 4,
          keyTakeaways: [
            'Always power the phone completely off before touching port interiors.',
            'Use wood or plastic tools only — metal needles can bend gold contacts.',
            'Pull lint gently outward along the outer rim, away from center pins.',
          ],
        ),
        TutorialLesson(
          id: 'm2',
          title: 'Lithium-Ion Battery Health Habits',
          summary: 'Diagnose software drain versus physical battery degradation.',
          durationMinutes: 5,
          keyTakeaways: [
            'Check 24-hour battery usage stats before assuming hardware failure.',
            'Stop using a phone immediately if the back panel swells or smells sweet.',
            'Keep daily charge cycles between 20% and 80% for longer cell lifespan.',
          ],
        ),
        TutorialLesson(
          id: 'm3',
          title: 'When to DIY vs Visit a Lab',
          summary: 'Know which smartphone jobs are low-risk and which require micro-soldering.',
          durationMinutes: 4,
          keyTakeaways: [
            'Cleaning ports, software resets, and screen protectors are safe DIY wins.',
            'Liquid damage corrosion and cracked OLEDs deserve professional bench work.',
          ],
        ),
      ],
      quiz: [
        TutorialQuizQuestion(
          question: 'Which tool is safest for removing lint from a charging port?',
          options: ['Metal sewing needle', 'Wooden toothpick', 'Safety pin'],
          correctIndex: 1,
          explanation: 'A non-conductive wooden or plastic pick avoids shorting or bending connector pins.',
        ),
        TutorialQuizQuestion(
          question: 'What should you do if a phone battery appears swollen?',
          options: [
            'Press it flat with a clamp',
            'Charge it to 100% overnight',
            'Stop using it and get professional replacement',
          ],
          correctIndex: 2,
          explanation: 'Swollen lithium-ion cells are a thermal hazard and should never be compressed or punctured.',
        ),
      ],
    ),
    RepairTutorial(
      id: 'tut-laptop-thermals',
      topicId: 'laptop',
      title: 'Laptop Cooling & Upgrade Basics',
      subtitle: 'Eliminate overheating, handle ESD safely, and speed up aging machines.',
      difficulty: RepairDifficulty.moderate,
      toolsCovered: ['Precision Phillips driver', 'Plastic spudger', 'Compressed air'],
      lessons: [
        TutorialLesson(
          id: 'l1',
          title: 'Static Safety & Battery Disconnect',
          summary: 'Prep your workspace and neutralize static charge before opening covers.',
          durationMinutes: 5,
          keyTakeaways: [
            'Shut down fully — never work on a laptop left in Sleep or Fast Startup.',
            'Disconnect the internal battery ribbon cable before touching board parts.',
            'Map screw positions on paper because lengths often vary.',
          ],
        ),
        TutorialLesson(
          id: 'l2',
          title: 'Proper Fan & Heatsink Cleaning',
          summary: 'Clear trapped dust carpets without damaging bearings or fan blades.',
          durationMinutes: 6,
          keyTakeaways: [
            'Hold fan blades stationary while blasting short upright bursts of dry air.',
            'Never tilt compressed air cans upside down — freezing liquid harms electronics.',
          ],
        ),
        TutorialLesson(
          id: 'l3',
          title: 'Spotting Software vs Storage Bottlenecks',
          summary: 'Distinguish bloated startup apps from failing drives or low RAM.',
          durationMinutes: 5,
          keyTakeaways: [
            'Maintain at least 20% free space on SSDs to avoid slow write amplification.',
            'Trim unneeded startup programs before buying replacement hardware.',
          ],
        ),
      ],
      quiz: [
        TutorialQuizQuestion(
          question: 'Why should you hold fan blades still when using compressed air?',
          options: [
            'To avoid over-spinning and damaging the bearing',
            'To keep dust inside the casing',
            'To speed up Windows startup',
          ],
          correctIndex: 0,
          explanation: 'High-speed spinning from compressed air can wear out bearings or induce reverse voltage.',
        ),
        TutorialQuizQuestion(
          question: 'How much free SSD space helps keep write performance snappy?',
          options: ['At least 1%', 'At least 20%', 'No free space needed'],
          correctIndex: 1,
          explanation: 'Keeping roughly 20% free allows the SSD controller to perform wear leveling cleanly.',
        ),
      ],
    ),
    RepairTutorial(
      id: 'tut-vehicle-basics',
      topicId: 'vehicle',
      title: 'Roadside & Vehicle Checks 101',
      subtitle: 'Build confidence with safe jump-starts, fluid levels, and tire inspections.',
      difficulty: RepairDifficulty.easy,
      toolsCovered: ['Jumper cables', 'Digital PSI gauge', 'Safety gloves'],
      lessons: [
        TutorialLesson(
          id: 'v1',
          title: 'Jump-Start Sequence Without Sparks',
          summary: 'Memorize the exact red-to-black order that keeps gas vapors safe.',
          durationMinutes: 5,
          keyTakeaways: [
            'Attach red (+) to dead battery first, then red (+) to good battery.',
            'Attach final black (-) clamp to bare unpainted metal on the dead car’s engine block.',
            'Remove clamps in exact reverse order once running.',
          ],
        ),
        TutorialLesson(
          id: 'v2',
          title: 'Reading Dipsticks & Fluid Tanks Safely',
          summary: 'Inspect oil, coolant, and washer fluid without burn risk.',
          durationMinutes: 4,
          keyTakeaways: [
            'Always wait for the engine to cool completely before opening coolant caps.',
            'Wipe the oil dipstick clean once before taking the actual level reading.',
          ],
        ),
        TutorialLesson(
          id: 'v3',
          title: 'Tire Pressure & Tread Wear Signs',
          summary: 'Use the door-jamb sticker — never the tire sidewall maximum.',
          durationMinutes: 4,
          keyTakeaways: [
            'Check PSI when tires are cold for the most accurate number.',
            'Uneven shoulder wear signals alignment or under-inflation issues.',
          ],
        ),
      ],
      quiz: [
        TutorialQuizQuestion(
          question: 'Where should the final black (-) jumper clamp connect?',
          options: [
            'Directly on the dead battery negative post',
            'Unpainted metal ground on the dead car engine/frame',
            'Painted plastic bumper trim',
          ],
          correctIndex: 1,
          explanation: 'Grounding away from the battery prevents sparks near vented hydrogen gas.',
        ),
        TutorialQuizQuestion(
          question: 'Where is your car’s recommended tire PSI listed?',
          options: [
            'Driver-side door jamb sticker',
            'Inside the glovebox fuse cover',
            'Max PSI printed on the tire sidewall',
          ],
          correctIndex: 0,
          explanation: 'The door-jamb placard gives the manufacturer’s recommended cold inflation pressure.',
        ),
      ],
    ),
    RepairTutorial(
      id: 'tut-electrical-safety',
      topicId: 'electrical',
      title: 'Home Electrical Safety Primer',
      subtitle: 'Understand breakers, GFCIs, and non-contact voltage verification.',
      difficulty: RepairDifficulty.moderate,
      toolsCovered: ['Non-contact voltage tester', 'Insulated screwdriver'],
      lessons: [
        TutorialLesson(
          id: 'e1',
          title: 'How Circuit Breakers & GFCIs Protect You',
          summary: 'Recognize overload trips versus ground-fault protection.',
          durationMinutes: 5,
          keyTakeaways: [
            'A tripped breaker often rests in the center — flip fully OFF before ON.',
            'One GFCI outlet in a bath or garage can protect multiple downstream outlets.',
          ],
        ),
        TutorialLesson(
          id: 'e2',
          title: 'Test Before You Touch Every Time',
          summary: 'Develop the zero-voltage verification habit before any outlet work.',
          durationMinutes: 4,
          keyTakeaways: [
            'Confirm your voltage tester works on a known live source first.',
            'Stop immediately if you see charring, smell ozone, or feel a warm breaker.',
          ],
        ),
      ],
      quiz: [
        TutorialQuizQuestion(
          question: 'Why test a voltage tester on a known live outlet first?',
          options: [
            'To drain its battery',
            'To verify the tester itself is working properly',
            'To reset the breaker',
          ],
          correctIndex: 1,
          explanation: 'Always confirm test gear works before trusting it to show a circuit is dead.',
        ),
      ],
    ),
    RepairTutorial(
      id: 'tut-plumbing-mastery',
      topicId: 'plumbing',
      title: 'Plumbing Leak Diagnosis Mastery',
      subtitle: 'Stop drips fast by identifying valves, seals, and cartridges accurately.',
      difficulty: RepairDifficulty.easy,
      toolsCovered: ['Adjustable wrench', 'Basin towel', 'PTFE tape'],
      lessons: [
        TutorialLesson(
          id: 'p1',
          title: 'Locating Local & Main Shut-Off Valves',
          summary: 'Save flooring during leaks by turning off water quickly.',
          durationMinutes: 4,
          keyTakeaways: [
            'Turn sink angle valves clockwise until snug to shut off supply.',
            'Open the faucet briefly afterward to bleed trapped pressure.',
          ],
        ),
        TutorialLesson(
          id: 'p2',
          title: 'Diagnosing Faucets vs Running Toilets',
          summary: 'Match common symptoms to cheap seal or flapper swaps.',
          durationMinutes: 5,
          keyTakeaways: [
            'A hissing toilet tank usually points to a warped flapper or high float.',
            'Photograph clips and cartridge orientation before removal.',
          ],
        ),
      ],
      quiz: [
        TutorialQuizQuestion(
          question: 'Which direction closes a standard under-sink shut-off valve?',
          options: ['Clockwise', 'Counter-clockwise', 'Pull straight outward'],
          correctIndex: 0,
          explanation: 'Righty-tighty (clockwise) shuts off standard angle valves.',
        ),
      ],
    ),
  ];
}
