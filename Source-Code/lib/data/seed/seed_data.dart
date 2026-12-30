import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../models/repair_recommendation.dart';
import '../models/repair_step.dart';
import '../models/repair_topic.dart';
import '../models/work_record.dart';

abstract final class SeedData {
  static const List<RepairTopic> topics = [
    RepairTopic(
      id: 'mobile',
      name: 'Mobile',
      subtitle: 'Screens, batteries, ports & audio',
      overview:
          'Troubleshoot phone battery drain, charging port lint, muffled speakers, and cracked protectors safely at home.',
      icon: Icons.smartphone_rounded,
      accentColor: Color(0xFF155EEF),
      safetyTip:
          'Power off the phone before probing charging ports, and never puncture or bend a swollen lithium-ion battery.',
      essentialTools: [
        'Wooden or plastic pick',
        'Microfiber cloth',
        'Isopropyl alcohol (90%+)',
        'SIM ejector pin',
      ],
      commonSymptoms: [
        'Cable feels loose or stops fast-charging',
        'Battery drops rapidly below 30%',
        'Speaker or earpiece sounds muffled',
      ],
    ),
    RepairTopic(
      id: 'laptop',
      name: 'Laptop',
      subtitle: 'Thermals, fans, RAM & storage',
      overview:
          'Eliminate loud fan noise, thermal throttling, sluggish boot times, and dusty vents with safe preventive care.',
      icon: Icons.laptop_mac_rounded,
      accentColor: Color(0xFF1D4ED8),
      safetyTip:
          'Shut down completely, unplug the charger, and discharge static electricity before opening the bottom cover.',
      essentialTools: [
        'Precision Phillips screwdriver',
        'Compressed air duster',
        'Plastic spudger / pry tool',
        'Anti-static wrist strap',
      ],
      commonSymptoms: [
        'Laptop runs hot and fan spins loudly',
        'Slow startup or freezing apps',
        'Sticky keys or loose hinge screws',
      ],
    ),
    RepairTopic(
      id: 'vehicle',
      name: 'Vehicle',
      subtitle: 'Battery, fluids, tires & wipers',
      overview:
          'Handle essential roadside checks, safe battery jump-starts, fluid top-ups, and tire pressure upkeep with confidence.',
      icon: Icons.directions_car_rounded,
      accentColor: Color(0xFF0F3D99),
      safetyTip:
          'Engage the parking brake on level ground and wear eye protection and gloves whenever working under the hood.',
      essentialTools: [
        'Jumper cables or jump pack',
        'Digital tire pressure gauge',
        'Clean lint-free shop rags',
        'Safety gloves & flashlight',
      ],
      commonSymptoms: [
        'Engine clicks and refuses to crank',
        'Low tire pressure warning light',
        'Streaking wiper blades in rain',
      ],
    ),
    RepairTopic(
      id: 'electrical',
      name: 'Electrical',
      subtitle: 'Breakers, switches & outlets',
      overview:
          'Safe, step-by-step checks for tripped circuits, loose wall plates, flickering fixtures, and GFCI resets.',
      icon: Icons.bolt_rounded,
      accentColor: Color(0xFF0E7490),
      safetyTip:
          'Shut off power at the breaker panel and verify zero voltage with a non-contact tester before touching wiring.',
      essentialTools: [
        'Non-contact voltage tester',
        'Insulated screwdrivers',
        'Flashlight or headlamp',
        'Wire stripper (for replacements)',
      ],
      commonSymptoms: [
        'Outlet stopped working after appliance use',
        'Breaker trips repeatedly under load',
        'Light bulb flickers or buzzes',
      ],
    ),
    RepairTopic(
      id: 'plumbing',
      name: 'Plumbing',
      subtitle: 'Faucets, drains, toilets & leaks',
      overview:
          'Diagnose everyday water leaks, restore proper flow, and swap worn seals before minor drips become costly damage.',
      icon: Icons.water_drop_rounded,
      accentColor: Color(0xFF0284C7),
      safetyTip:
          'Always close the local shut-off valve and relieve water pressure before loosening any fitting.',
      essentialTools: [
        'Adjustable wrench',
        'Basin towel & bucket',
        'Plumber’s tape (PTFE)',
        'Needle-nose pliers',
      ],
      commonSymptoms: [
        'Dripping faucet handle or spout',
        'Slow sink or shower drain',
        'Toilet refilling every few minutes',
      ],
    ),
    RepairTopic(
      id: 'appliances',
      name: 'Appliances',
      subtitle: 'Washers, dishwashers & fridges',
      overview:
          'Keep essential household machines efficient by clearing filters, inspecting seals, and resolving drainage stalls.',
      icon: Icons.kitchen_rounded,
      accentColor: Color(0xFF1D4ED8),
      safetyTip:
          'Unplug the appliance from the wall outlet or switch off its dedicated breaker before opening access panels.',
      essentialTools: [
        'Hex / Torx driver bit set',
        'Soft scrub brush',
        'Microfiber cloths',
        'Shallow drip pan',
      ],
      commonSymptoms: [
        'Dishwasher leaves cloudy residue or standing water',
        'Refrigerator runs constantly and feels warm',
        'Washing machine vibrates or fails to drain',
      ],
    ),
    RepairTopic(
      id: 'carpentry',
      name: 'Carpentry & Doors',
      subtitle: 'Hinges, latches & hardware',
      overview:
          'Realign sagging interior doors, silence squeaking hinges, and reinforce loose cabinet pulls with lasting fixes.',
      icon: Icons.door_front_door_rounded,
      accentColor: Color(0xFF334E88),
      safetyTip:
          'Wear safety glasses when driving screws overhead or sanding rough wood edges.',
      essentialTools: [
        'Phillips & flathead screwdrivers',
        'Wood shims & toothpicks',
        'Rubber mallet',
        'Silicone lubricant spray',
      ],
      commonSymptoms: [
        'Door rubs frame or fails to latch',
        'Loud squeaking on every swing',
        'Cabinet handle wobbles loose',
      ],
    ),
    RepairTopic(
      id: 'walls',
      name: 'Walls & Paint',
      subtitle: 'Drywall patches, caulk & touch-ups',
      overview:
          'Erase anchor holes, refresh failing bathroom caulk lines, and blend touch-up paint cleanly without flashing.',
      icon: Icons.format_paint_rounded,
      accentColor: Color(0xFF2E6CE6),
      safetyTip:
          'Ensure steady ventilation when sanding spackle or applying silicone sealants.',
      essentialTools: [
        '4-inch putty knife',
        'Medium & fine sanding sponge',
        'Utility knife',
        'Caulking gun',
      ],
      commonSymptoms: [
        'Peeling or mold-stained tub caulk',
        'Small dents or wall anchor holes',
        'Hairline seam cracks near corners',
      ],
    ),
    RepairTopic(
      id: 'hvac',
      name: 'HVAC & Airflow',
      subtitle: 'Filters, vents & thermostats',
      overview:
          'Improve indoor air quality, balance warm and cool rooms, and cut unnecessary energy waste through routine upkeep.',
      icon: Icons.air_rounded,
      accentColor: Color(0xFF0B63CE),
      safetyTip:
          'Turn the thermostat to OFF before removing return grates or changing furnace/air handler filters.',
      essentialTools: [
        'Replacement pleated filter',
        'Vacuum hose with brush attachment',
        'Screwdriver',
        'Digital room thermometer',
      ],
      commonSymptoms: [
        'Weak airflow from supply registers',
        'Dust buildup around return vent',
        'Temperature swings between rooms',
      ],
    ),
  ];

  static const List<RepairRecommendation> recommendations = [
    RepairRecommendation(
      id: 'rec-mobile-charging-port',
      topicId: 'mobile',
      title: 'Clean Charging Port & Speaker Mesh',
      summary:
          'Safely lift compacted pocket lint from USB-C/Lightning ports and restore crisp charging and speaker audio.',
      difficulty: RepairDifficulty.easy,
      safetyLevel: SafetyLevel.low,
      estimatedMinutes: 15,
      estimatedSavings: 55,
      priorityScore: 95,
      safetyNotes: [
        'Power off the device completely before cleaning inside any port.',
        'Never use metal needles or paperclips — use a wooden or plastic pick only.',
      ],
      tools: ['Wooden toothpick', 'Soft anti-static brush', 'Bright flashlight'],
      materials: ['Microfiber cloth', 'Short blast of dry air (optional)'],
      tags: ['mobile', 'phone', 'charging', 'speaker', 'usb-c'],
      steps: [
        RepairStep(
          id: 's1',
          title: 'Power off and inspect with a flashlight',
          instruction:
              'Shut the phone down and shine a light directly into the charging port to spot packed dust or fuzz along the back wall.',
          estimatedMinutes: 3,
        ),
        RepairStep(
          id: 's2',
          title: 'Loosen lint gently with a plastic/wood pick',
          instruction:
              'Glide the pick lightly along the outer rim avoiding the center connector pins. Pull debris outward in small strokes.',
          tip: 'Keep pressure gentle so connector prongs remain straight.',
          estimatedMinutes: 6,
        ),
        RepairStep(
          id: 's3',
          title: 'Brush speaker grille and screen bezel',
          instruction:
              'Sweep a soft dry brush across the earpiece and bottom speaker slots to dislodge compacted particles.',
          estimatedMinutes: 3,
        ),
        RepairStep(
          id: 's4',
          title: 'Power on and verify snug cable fit',
          instruction:
              'Plug in a known-good charger — the cable should seat flush with a crisp click and begin fast-charging immediately.',
          estimatedMinutes: 3,
        ),
      ],
    ),
    RepairRecommendation(
      id: 'rec-mobile-battery',
      topicId: 'mobile',
      title: 'Fix Rapid Phone Battery Drain',
      summary:
          'Audit rogue background apps, reset adaptive battery stats, and tune display power settings to regain all-day charge.',
      difficulty: RepairDifficulty.easy,
      safetyLevel: SafetyLevel.low,
      estimatedMinutes: 20,
      estimatedSavings: 85,
      priorityScore: 90,
      safetyNotes: [
        'If the rear casing feels bowed or the phone gets hot while idle, seek professional battery replacement.',
      ],
      tools: ['Original or certified charger'],
      materials: ['Software update check'],
      tags: ['mobile', 'battery', 'drain', 'phone', 'power'],
      steps: [
        RepairStep(
          id: 's1',
          title: 'Inspect 24-hour battery usage breakdown',
          instruction:
              'Open Settings → Battery to identify apps consuming disproportionate background energy or wake locks.',
          estimatedMinutes: 5,
        ),
        RepairStep(
          id: 's2',
          title: 'Restrict background sync & location access',
          instruction:
              'Switch infrequently used apps to “While Using” location and disable background refresh for social/shopping apps.',
          estimatedMinutes: 6,
        ),
        RepairStep(
          id: 's3',
          title: 'Install OS updates and restart device',
          instruction:
              'Apply pending system patches that fix modem/battery bugs, then reboot to clear stuck background processes.',
          estimatedMinutes: 5,
        ),
        RepairStep(
          id: 's4',
          title: 'Enable optimized charging limit',
          instruction:
              'Turn on Adaptive/Optimized Charging to keep battery health above 80% over the long term.',
          estimatedMinutes: 4,
        ),
      ],
    ),
    RepairRecommendation(
      id: 'rec-laptop-overheat',
      topicId: 'laptop',
      title: 'Clean Dusty Laptop Fans & Vents',
      summary:
          'Remove dust blankets blocking exhaust fins to drop CPU temperatures and eliminate constant loud fan noise.',
      difficulty: RepairDifficulty.moderate,
      safetyLevel: SafetyLevel.caution,
      estimatedMinutes: 30,
      estimatedSavings: 130,
      priorityScore: 92,
      safetyNotes: [
        'Unplug AC power and disconnect the internal battery cable before brushing components.',
        'Hold fan blades stationary when using compressed air so they do not over-spin.',
      ],
      tools: [
        'Precision Phillips screwdriver',
        'Plastic spudger',
        'Compressed air can',
      ],
      materials: ['Soft electronics brush', 'Microfiber cloth'],
      tags: ['laptop', 'fan', 'overheating', 'thermal', 'dust'],
      steps: [
        RepairStep(
          id: 's1',
          title: 'Shut down and prepare clean workspace',
          instruction:
              'Turn the laptop off fully (not sleep), unplug the charger, and place it upside down on a soft towel.',
          estimatedMinutes: 5,
        ),
        RepairStep(
          id: 's2',
          title: 'Remove base cover screws carefully',
          instruction:
              'Unscrew bottom panel fasteners and keep them mapped in order since some screws may vary in length.',
          estimatedMinutes: 8,
        ),
        RepairStep(
          id: 's3',
          title: 'Clear fan blades and heatsink fins',
          instruction:
              'Steady each fan gently with a finger and use short upright bursts of compressed air to blow dust outward.',
          tip: 'Never tilt a compressed-air can upside down — propellant liquid can frost the board.',
          estimatedMinutes: 10,
        ),
        RepairStep(
          id: 's4',
          title: 'Reassemble and confirm quieter airflow',
          instruction:
              'Snap the base cover back, tighten screws snug, boot up, and verify vents exhaust warm air freely under load.',
          estimatedMinutes: 7,
        ),
      ],
    ),
    RepairRecommendation(
      id: 'rec-laptop-slow-boot',
      topicId: 'laptop',
      title: 'Fix Slow Laptop Startup & Lag',
      summary:
          'Trim heavy startup programs, verify SSD health/free space, and clear thermal bottlenecks for snappier boot times.',
      difficulty: RepairDifficulty.easy,
      safetyLevel: SafetyLevel.low,
      estimatedMinutes: 25,
      estimatedSavings: 110,
      priorityScore: 86,
      safetyNotes: [
        'Back up important documents before deleting large cached files or modifying startup tools.',
      ],
      tools: ['Laptop charger'],
      materials: ['External drive (optional backup)'],
      tags: ['laptop', 'slow', 'startup', 'ssd', 'performance'],
      steps: [
        RepairStep(
          id: 's1',
          title: 'Disable unnecessary startup apps',
          instruction:
              'Open Task Manager → Startup (or System Settings → Login Items) and disable auto-launchers you rarely need immediately.',
          estimatedMinutes: 7,
        ),
        RepairStep(
          id: 's2',
          title: 'Free up at least 20% SSD capacity',
          instruction:
              'Remove old installers, clear Downloads, and empty the Trash so your SSD maintains fast write speeds.',
          estimatedMinutes: 8,
        ),
        RepairStep(
          id: 's3',
          title: 'Run security scan and update drivers',
          instruction:
              'Install pending OS/chipset updates and perform a quick malware check to rule out hidden background load.',
          estimatedMinutes: 10,
        ),
      ],
    ),
    RepairRecommendation(
      id: 'rec-vehicle-jumpstart',
      topicId: 'vehicle',
      title: 'Jump-Start a Dead Car Battery Safely',
      summary:
          'Follow the exact positive-to-negative clamp sequence to revive a drained 12V battery without risking sparks.',
      difficulty: RepairDifficulty.easy,
      safetyLevel: SafetyLevel.high,
      estimatedMinutes: 15,
      estimatedSavings: 95,
      priorityScore: 94,
      safetyNotes: [
        'Never connect the final negative clamp to the dead battery itself — ground it to bare unpainted engine metal.',
        'Remove rings/jewelry and wear eye protection before leaning over car batteries.',
      ],
      tools: ['Jumper cables or lithium jump starter', 'Safety gloves'],
      materials: ['Eye protection', 'Dry shop rag'],
      tags: ['vehicle', 'car', 'battery', 'jumpstart', 'roadside'],
      steps: [
        RepairStep(
          id: 's1',
          title: 'Position vehicles and shut both off',
          instruction:
              'Park the helper car close without touching bumpers, set both parking brakes, switch off ignitions, and open hoods.',
          estimatedMinutes: 4,
        ),
        RepairStep(
          id: 's2',
          title: 'Attach red (+) clamps first',
          instruction:
              'Clamp one red end to the dead battery (+) terminal, then the other red end to the good battery (+) terminal.',
          estimatedMinutes: 3,
        ),
        RepairStep(
          id: 's3',
          title: 'Attach black (-) clamps safely',
          instruction:
              'Clamp one black end to the good battery (-) terminal, and the final black end to an unpainted metal bolt on the dead car’s engine block.',
          estimatedMinutes: 3,
        ),
        RepairStep(
          id: 's4',
          title: 'Start vehicle and remove in reverse order',
          instruction:
              'Start the helper car, wait 2 minutes, start the dead car, then remove clamps in exact reverse order and drive 15+ minutes to recharge.',
          estimatedMinutes: 5,
        ),
      ],
    ),
    RepairRecommendation(
      id: 'rec-vehicle-fluids-tires',
      topicId: 'vehicle',
      title: 'Monthly Oil, Coolant & Tire Check',
      summary:
          'Complete a 20-minute under-hood and tire inspection to prevent overheating, uneven wear, and sudden breakdowns.',
      difficulty: RepairDifficulty.easy,
      safetyLevel: SafetyLevel.caution,
      estimatedMinutes: 20,
      estimatedSavings: 70,
      priorityScore: 85,
      safetyNotes: [
        'Wait until the engine is completely cool before opening the coolant reservoir cap.',
      ],
      tools: ['Digital tire pressure gauge', 'Portable inflator (if low)'],
      materials: ['Paper towels / shop rag', 'Owner’s manual specs'],
      tags: ['vehicle', 'car', 'oil', 'coolant', 'tires', 'maintenance'],
      steps: [
        RepairStep(
          id: 's1',
          title: 'Check engine oil level on level ground',
          instruction:
              'Pull the dipstick, wipe clean, reinsert fully, then read the oil mark — it should sit cleanly between MIN and MAX.',
          estimatedMinutes: 5,
        ),
        RepairStep(
          id: 's2',
          title: 'Verify coolant & washer fluid reservoirs',
          instruction:
              'Check translucent tank levels from the outside without opening hot pressurized caps. Top off washer fluid if low.',
          estimatedMinutes: 5,
        ),
        RepairStep(
          id: 's3',
          title: 'Measure cold tire pressures',
          instruction:
              'Match all four tires (plus spare if accessible) to the PSI sticker inside the driver-side door jamb.',
          estimatedMinutes: 10,
        ),
      ],
    ),
    RepairRecommendation(
      id: 'rec-leaky-faucet',
      topicId: 'plumbing',
      title: 'Fix a Dripping Single-Handle Faucet',
      summary:
          'Replace a worn cartridge or O-ring to eliminate persistent drips and reduce wasted water.',
      difficulty: RepairDifficulty.moderate,
      safetyLevel: SafetyLevel.caution,
      estimatedMinutes: 35,
      estimatedSavings: 140,
      priorityScore: 96,
      safetyNotes: [
        'Turn off both hot and cold shut-off valves under the sink.',
        'Cover the drain stopper so tiny screws cannot slip down.',
      ],
      tools: [
        'Hex key (Allen wrench)',
        'Adjustable wrench',
        'Slip-joint pliers',
        'Small towel',
      ],
      materials: [
        'Compatible replacement cartridge',
        'Silicone plumber’s grease',
        'Replacement O-ring kit',
      ],
      tags: ['leak', 'faucet', 'kitchen', 'water'],
      steps: [
        RepairStep(
          id: 's1',
          title: 'Shut off supply and open faucet',
          instruction:
              'Close both supply valves under the sink, then lift the faucet handle to release trapped pressure.',
          tip: 'Place a shallow bowl below the valves in case they seep slightly.',
          estimatedMinutes: 5,
        ),
        RepairStep(
          id: 's2',
          title: 'Remove the handle and trim cap',
          instruction:
              'Pop off the decorative cap with a flat blade, loosen the set screw with a hex key, and lift the handle straight up.',
          estimatedMinutes: 7,
        ),
        RepairStep(
          id: 's3',
          title: 'Pull out the worn cartridge',
          instruction:
              'Unscrew the retaining nut with an adjustable wrench and pull the old cartridge upward. Note its front-to-back orientation.',
          tip: 'Snap a quick phone photo before removing clips so reassembly is effortless.',
          estimatedMinutes: 8,
        ),
        RepairStep(
          id: 's4',
          title: 'Clean seat and install new cartridge',
          instruction:
              'Wipe mineral buildup inside the valve body, coat new O-rings lightly with plumber’s grease, and press the replacement firmly into place.',
          estimatedMinutes: 8,
        ),
        RepairStep(
          id: 's5',
          title: 'Reassemble and leak-test',
          instruction:
              'Tighten the retaining nut snug (do not over-torque), reattach the handle, and slowly reopen both supply valves while checking for drips.',
          estimatedMinutes: 7,
        ),
      ],
    ),
    RepairRecommendation(
      id: 'rec-running-toilet',
      topicId: 'plumbing',
      title: 'Stop a Continuously Running Toilet',
      summary:
          'Swap a warped rubber flapper and tune the fill-valve float to stop phantom refilling.',
      difficulty: RepairDifficulty.easy,
      safetyLevel: SafetyLevel.low,
      estimatedMinutes: 20,
      estimatedSavings: 95,
      priorityScore: 93,
      safetyNotes: [
        'Tank water is clean supply water, but shut off the angle valve before draining the tank.',
      ],
      tools: ['Sponge', 'Small bucket', 'Adjustable wrench (if needed)'],
      materials: ['Universal 2-inch or 3-inch flapper', 'Dry paper towel'],
      tags: ['toilet', 'bathroom', 'flapper', 'water'],
      steps: [
        RepairStep(
          id: 's1',
          title: 'Inspect the tank internals',
          instruction:
              'Remove the tank lid and set it flat on a towel. Check whether water is spilling into the overflow tube or sneaking past the flapper.',
          estimatedMinutes: 4,
        ),
        RepairStep(
          id: 's2',
          title: 'Shut off supply and drain tank',
          instruction:
              'Turn the wall shut-off valve clockwise, flush once to drain the tank, and soak up remaining water around the flapper seat.',
          estimatedMinutes: 5,
        ),
        RepairStep(
          id: 's3',
          title: 'Replace the flapper and chain',
          instruction:
              'Unhook the old flapper ears and chain from the flush arm, clean the rim, and snap the new flapper squarely onto the posts.',
          tip: 'Leave roughly half an inch of slack in the chain so it never pulls the flapper open.',
          estimatedMinutes: 6,
        ),
        RepairStep(
          id: 's4',
          title: 'Refill and verify shutoff',
          instruction:
              'Reopen the valve, let the tank fill, and confirm the water stops about 1 inch below the overflow tube with zero hissing.',
          estimatedMinutes: 5,
        ),
      ],
    ),
    RepairRecommendation(
      id: 'rec-gfci-reset',
      topicId: 'electrical',
      title: 'Restore a Dead Outlet via GFCI Reset',
      summary:
          'Locate upstream tripped GFCI protection and safely test outlet power across damp zones.',
      difficulty: RepairDifficulty.easy,
      safetyLevel: SafetyLevel.caution,
      estimatedMinutes: 15,
      estimatedSavings: 110,
      priorityScore: 91,
      safetyNotes: [
        'Stop immediately if you smell burning, notice scorching, or the GFCI refuses to latch.',
        'Keep hands completely dry when pressing TEST/RESET buttons.',
      ],
      tools: ['Non-contact voltage tester', 'Small lamp to verify power'],
      materials: ['Masking tape (for panel labeling)'],
      tags: ['outlet', 'gfci', 'kitchen', 'breaker'],
      steps: [
        RepairStep(
          id: 's1',
          title: 'Unplug all loads on the circuit',
          instruction:
              'Disconnect appliances or chargers from the dead outlet and nearby kitchen, bath, or garage outlets.',
          estimatedMinutes: 3,
        ),
        RepairStep(
          id: 's2',
          title: 'Locate and reset the GFCI receptacle',
          instruction:
              'Check bathrooms, garages, and exterior walls for outlets with TEST/RESET buttons. Press RESET firmly until you hear a crisp click.',
          estimatedMinutes: 5,
        ),
        RepairStep(
          id: 's3',
          title: 'Verify breaker position',
          instruction:
              'If power is still off, inspect the main breaker panel for a switch resting in the middle position. Flip fully OFF, then ON.',
          estimatedMinutes: 4,
        ),
        RepairStep(
          id: 's4',
          title: 'Confirm outlet function',
          instruction:
              'Plug in a simple lamp to verify power returned, then reconnect appliances one at a time to spot any faulty device.',
          estimatedMinutes: 3,
        ),
      ],
    ),
    RepairRecommendation(
      id: 'rec-hvac-filter',
      topicId: 'hvac',
      title: 'Replace HVAC Return Air Filter',
      summary:
          'Swap a clogged pleated filter to boost airflow, protect the blower motor, and reduce dust.',
      difficulty: RepairDifficulty.easy,
      safetyLevel: SafetyLevel.low,
      estimatedMinutes: 10,
      estimatedSavings: 45,
      priorityScore: 89,
      safetyNotes: [
        'Set the thermostat mode to OFF so dust is not pulled directly into the blower wheel.',
      ],
      tools: ['Step stool (if ceiling return)', 'Vacuum brush nozzle'],
      materials: ['Correct-size MERV 8–11 filter', 'Permanent marker'],
      tags: ['filter', 'airflow', 'seasonal', 'energy'],
      steps: [
        RepairStep(
          id: 's1',
          title: 'Turn off the system',
          instruction:
              'Switch the thermostat to OFF and wait 30 seconds for the blower fan to coast down.',
          estimatedMinutes: 2,
        ),
        RepairStep(
          id: 's2',
          title: 'Remove the old filter gently',
          instruction:
              'Release the grille latches or slide the filter straight out. Keep the dusty side facing up so debris stays trapped.',
          estimatedMinutes: 3,
        ),
        RepairStep(
          id: 's3',
          title: 'Vacuum the return frame',
          instruction:
              'Quickly vacuum dust from the vent louvers and ledge before fitting the clean filter.',
          estimatedMinutes: 2,
        ),
        RepairStep(
          id: 's4',
          title: 'Insert new filter matching arrow',
          instruction:
              'Write today’s date on the cardboard frame, align the AIRFLOW arrow toward the duct/furnace, latch shut, and restore the thermostat.',
          estimatedMinutes: 3,
        ),
      ],
    ),
    RepairRecommendation(
      id: 'rec-dishwasher-drain',
      topicId: 'appliances',
      title: 'Clear Standing Water in a Dishwasher',
      summary:
          'Clean the bottom sump filter and inspect the drain hose loop to restore full drainage.',
      difficulty: RepairDifficulty.moderate,
      safetyLevel: SafetyLevel.caution,
      estimatedMinutes: 30,
      estimatedSavings: 165,
      priorityScore: 87,
      safetyNotes: [
        'Disconnect power at the breaker or unplug before reaching near the impeller cavity.',
        'Watch for sharp broken glass shards inside the sump trap.',
      ],
      tools: ['Rubber gloves', 'Soft bottle brush', 'Flashlight'],
      materials: ['Warm soapy water', 'Old towels', 'White vinegar (1 cup)'],
      tags: ['dishwasher', 'drain', 'kitchen', 'filter'],
      steps: [
        RepairStep(
          id: 's1',
          title: 'Remove lower rack and inspect basin',
          instruction:
              'Pull the bottom rack completely out and bail excess standing water into a shallow pan using a cup and sponge.',
          estimatedMinutes: 6,
        ),
        RepairStep(
          id: 's2',
          title: 'Twist out and scrub the filter assembly',
          instruction:
              'Unlock the cylindrical fine filter and flat mesh screen. Rinse under hot water with dish soap and a soft brush.',
          estimatedMinutes: 8,
        ),
        RepairStep(
          id: 's3',
          title: 'Check the sump cavity for obstructions',
          instruction:
              'Shine a flashlight into the drain well and carefully remove labels, seeds, or glass pieces blocking the port.',
          estimatedMinutes: 8,
        ),
        RepairStep(
          id: 's4',
          title: 'Reinstall filter and run rinse cycle',
          instruction:
              'Seat the filter snugly until locked, place a cup of white vinegar upright on the top rack, and run a hot rinse cycle.',
          estimatedMinutes: 8,
        ),
      ],
    ),
    RepairRecommendation(
      id: 'rec-squeaky-door',
      topicId: 'carpentry',
      title: 'Silence Squeaking & Sagging Door Hinges',
      summary:
          'Tighten stripped hinge screws and lubricate pins so interior doors swing quietly and latch cleanly.',
      difficulty: RepairDifficulty.easy,
      safetyLevel: SafetyLevel.low,
      estimatedMinutes: 18,
      estimatedSavings: 70,
      priorityScore: 84,
      safetyNotes: [
        'Remove only one hinge pin at a time so the door stays supported.',
      ],
      tools: ['Phillips screwdriver', 'Hammer', 'Flat nail punch'],
      materials: [
        'Dry silicone or PTFE lubricant',
        '3-inch wood screw',
        'Wooden toothpicks & wood glue',
      ],
      tags: ['door', 'hinge', 'squeak', 'alignment'],
      steps: [
        RepairStep(
          id: 's1',
          title: 'Check for loose hinge screws',
          instruction:
              'Open the door halfway and test each hinge screw. Replace one upper frame screw with a 3-inch screw anchored into the wall stud.',
          estimatedMinutes: 6,
        ),
        RepairStep(
          id: 's2',
          title: 'Repair stripped screw holes if needed',
          instruction:
              'If a screw spins freely, coat two toothpicks in wood glue, tap them flush into the hole, let tack briefly, then drive the screw back.',
          estimatedMinutes: 5,
        ),
        RepairStep(
          id: 's3',
          title: 'Clean and lubricate the hinge pins',
          instruction:
              'Tap each pin partway out, wipe away dark grit, spray dry silicone lubricant lightly, and tap the pin back flush.',
          estimatedMinutes: 7,
        ),
      ],
    ),
    RepairRecommendation(
      id: 'rec-drywall-patch',
      topicId: 'walls',
      title: 'Patch Anchor Holes & Nail Pops Cleanly',
      summary:
          'Fill small drywall damage smoothly, feather the edges, and prep for seamless touch-up paint.',
      difficulty: RepairDifficulty.easy,
      safetyLevel: SafetyLevel.low,
      estimatedMinutes: 25,
      estimatedSavings: 85,
      priorityScore: 81,
      safetyNotes: [
        'Wear a dust mask when sanding dried spackle in small enclosed spaces.',
      ],
      tools: ['4-inch putty knife', 'Fine sanding sponge (180–220 grit)'],
      materials: ['Lightweight spackle', 'Self-adhesive mesh patch', 'Primer'],
      tags: ['drywall', 'patch', 'paint', 'walls'],
      steps: [
        RepairStep(
          id: 's1',
          title: 'Remove loose paper and debris',
          instruction:
              'Press slightly around the hole with the putty knife handle to create a shallow dimple rather than a raised ridge.',
          estimatedMinutes: 5,
        ),
        RepairStep(
          id: 's2',
          title: 'Apply thin crisscross spackle coat',
          instruction:
              'Press spackle firmly into the cavity, scraping excess flush at a 45-degree angle.',
          tip: 'Two thin coats dry faster and sand flatter than one thick blob.',
          estimatedMinutes: 8,
        ),
        RepairStep(
          id: 's3',
          title: 'Sand feather-smooth once dry',
          instruction:
              'Lightly buff the dried patch with a fine sponge until you can run a fingertip across without feeling an edge.',
          estimatedMinutes: 7,
        ),
        RepairStep(
          id: 's4',
          title: 'Spot-prime before paint touch-up',
          instruction:
              'Dab a thin layer of primer over the patch so the final paint sheen matches the surrounding wall.',
          estimatedMinutes: 5,
        ),
      ],
    ),
    RepairRecommendation(
      id: 'rec-tub-caulk',
      topicId: 'walls',
      title: 'Reseal Cracked Shower & Tub Caulk',
      summary:
          'Strip brittle silicone seams and lay a clean waterproof bead to protect framing behind tile.',
      difficulty: RepairDifficulty.moderate,
      safetyLevel: SafetyLevel.caution,
      estimatedMinutes: 45,
      estimatedSavings: 180,
      priorityScore: 79,
      safetyNotes: [
        'Run the exhaust fan or crack a window while curing silicone sealant.',
        'Point utility knife blades away from your body when stripping old caulk.',
      ],
      tools: ['Caulk scraper tool', 'Caulking gun', 'Painter’s tape'],
      materials: ['100% silicone bath caulk', 'Rubbing alcohol', 'Paper towels'],
      tags: ['caulk', 'bathroom', 'sealant', 'waterproof'],
      steps: [
        RepairStep(
          id: 's1',
          title: 'Strip every trace of old caulk',
          instruction:
              'Lift and scrape away all loose silicone from both tile and tub surfaces. Avoid scratching acrylic tubs.',
          estimatedMinutes: 15,
        ),
        RepairStep(
          id: 's2',
          title: 'Degrease and dry thoroughly',
          instruction:
              'Wipe the seam with rubbing alcohol and let dry completely so the new bead adheres tightly.',
          estimatedMinutes: 8,
        ),
        RepairStep(
          id: 's3',
          title: 'Tape straight edges and apply bead',
          instruction:
              'Run parallel strips of painter’s tape 1/8 inch above and below the seam, then pull one continuous silicone bead.',
          estimatedMinutes: 12,
        ),
        RepairStep(
          id: 's4',
          title: 'Tool smooth and peel tape immediately',
          instruction:
              'Smooth the bead lightly with a damp fingertip or caulk tool, pull tape at a 45° angle right away, and let cure 24 hours.',
          estimatedMinutes: 10,
        ),
      ],
    ),
    RepairRecommendation(
      id: 'rec-fridge-coils',
      topicId: 'appliances',
      title: 'Clean Refrigerator Condenser Coils',
      summary:
          'Remove dust blankets trapping heat behind or underneath your fridge to cut run time and noise.',
      difficulty: RepairDifficulty.easy,
      safetyLevel: SafetyLevel.caution,
      estimatedMinutes: 20,
      estimatedSavings: 125,
      priorityScore: 76,
      safetyNotes: [
        'Unplug the refrigerator before reaching near exposed cooling fans or wiring.',
      ],
      tools: ['Coil brush', 'Vacuum crevice attachment', 'Flashlight'],
      materials: ['Microfiber cloth'],
      tags: ['fridge', 'cooling', 'coils', 'energy'],
      steps: [
        RepairStep(
          id: 's1',
          title: 'Unplug and access the coil panel',
          instruction:
              'Pull the fridge out gently or pop off the front kick-plate grille to expose the condenser coils.',
          estimatedMinutes: 5,
        ),
        RepairStep(
          id: 's2',
          title: 'Loosen and vacuum dust buildup',
          instruction:
              'Gently brush dust along the coils while following closely with the vacuum nozzle to capture loosened debris.',
          estimatedMinutes: 10,
        ),
        RepairStep(
          id: 's3',
          title: 'Reinstall cover and restore power',
          instruction:
              'Snap the kick-plate back into place, leave 2 inches of wall clearance behind the cabinet, and plug back in.',
          estimatedMinutes: 5,
        ),
      ],
    ),
    RepairRecommendation(
      id: 'rec-breaker-audit',
      topicId: 'electrical',
      title: 'Diagnose & Label a Tripping Circuit',
      summary:
          'Map overloaded circuits, separate high-draw appliances, and update panel labels clearly.',
      difficulty: RepairDifficulty.advanced,
      safetyLevel: SafetyLevel.high,
      estimatedMinutes: 40,
      estimatedSavings: 210,
      priorityScore: 74,
      safetyNotes: [
        'Never remove the dead-front metal panel cover unless you are a licensed electrician.',
        'If a breaker feels hot or trips with nothing plugged in, call a qualified pro immediately.',
      ],
      tools: ['Plug-in tester or lamp', 'Smartphone'],
      materials: ['Printed panel labels', 'Permanent marker'],
      tags: ['breaker', 'panel', 'overload', 'safety'],
      steps: [
        RepairStep(
          id: 's1',
          title: 'List devices running when trip occurred',
          instruction:
              'Note space heaters, hair dryers, microwaves, or vacuums sharing the circuit — combined wattage often exceeds 1800W on 15A lines.',
          estimatedMinutes: 10,
        ),
        RepairStep(
          id: 's2',
          title: 'Reset safely and map outlets',
          instruction:
              'Turn the tripped breaker fully OFF then ON. Test nearby rooms with a small lamp to identify every outlet and light tied to it.',
          estimatedMinutes: 15,
        ),
        RepairStep(
          id: 's3',
          title: 'Redistribute loads and label panel',
          instruction:
              'Move high-wattage appliances to dedicated circuits and update the panel door card with clear room descriptions.',
          estimatedMinutes: 15,
        ),
      ],
    ),
  ];

  static List<WorkRecord> initialWorkRecords() {
    final now = DateTime.now();
    return [
      WorkRecord(
        id: 'wrk-101',
        recommendationId: 'rec-hvac-filter',
        topicId: 'hvac',
        title: 'Replace HVAC Return Air Filter',
        status: RepairStatus.completed,
        durationMinutes: 12,
        costSaved: 45,
        updatedAt: now.subtract(const Duration(days: 2)),
        notes: 'Installed 16x25x1 MERV 11 filter. Airflow improved immediately.',
      ),
      WorkRecord(
        id: 'wrk-102',
        recommendationId: 'rec-squeaky-door',
        topicId: 'carpentry',
        title: 'Silence Squeaking & Sagging Door Hinges',
        status: RepairStatus.completed,
        durationMinutes: 20,
        costSaved: 70,
        updatedAt: now.subtract(const Duration(days: 6)),
        notes: 'Bedroom door hinges lubricated with dry silicone; latch aligns now.',
      ),
      WorkRecord(
        id: 'wrk-103',
        recommendationId: 'rec-leaky-faucet',
        topicId: 'plumbing',
        title: 'Fix a Dripping Single-Handle Faucet',
        status: RepairStatus.inProgress,
        durationMinutes: 15,
        costSaved: 140,
        updatedAt: now.subtract(const Duration(hours: 5)),
        notes: 'Shut off supply and measured cartridge. Picking up replacement tonight.',
      ),
      WorkRecord(
        id: 'wrk-104',
        recommendationId: 'rec-tub-caulk',
        topicId: 'walls',
        title: 'Reseal Cracked Shower & Tub Caulk',
        status: RepairStatus.saved,
        durationMinutes: 45,
        costSaved: 180,
        updatedAt: now.subtract(const Duration(days: 1)),
        notes: 'Planned for Saturday morning while bathroom stays dry.',
      ),
    ];
  }
}
