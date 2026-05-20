class SquatWeekData {
  final int weekNumber;
  final String title;
  final String description;
  final int sets;
  final String reps;
  final String rest;
  final List<String> objectives;
  final List<String> observations;
  final double tetThreshold;

  const SquatWeekData({
    required this.weekNumber,
    required this.title,
    required this.description,
    required this.sets,
    required this.reps,
    required this.rest,
    required this.objectives,
    required this.observations,
    required this.tetThreshold,
  });
}

class SquatProtocolData {
  static const List<SquatWeekData> protocol = [
    SquatWeekData(
      weekNumber: 1,
      title: "Semaine 1",
      description: "Apprentissage Initial : Tracage & Consigne Vocale. Familiarisation avec le patron moteur du squat.",
      sets: 2,
      reps: "6-8",
      rest: "2 min",
      objectives: [
        "Trajectoire verticale des hanches (Tracage des hanches).",
        "Améliorer le score TET > 90%."
      ],
      observations: [
         "Évaluer si le patient maîtrise le geste sans feedback."
      ],
      tetThreshold: 90.0,
    ),
     SquatWeekData(
      weekNumber: 2,
      title: "Semaine 2",
      description: "Apprentissage Initial (Suite) : Tracage & Consigne Vocale.",
      sets: 3,
      reps: "8-10",
      rest: "2 min",
      objectives: [
         "Trajectoire verticale des hanches.",
        "Maintenir TET > 90% avec augmentation du volume."
      ],
      observations: [
         "Vérifier la constance du geste."
      ],
      tetThreshold: 90.0,
    ),
     // Add more weeks as needed...
  ];

  static SquatWeekData getWeekData(int week) {
     if(week < 1 || week > protocol.length) {
       return protocol.first; // fallback
     }
     return protocol[week - 1];
  }
}