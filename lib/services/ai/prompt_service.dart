class PromptService {
  static List<String> getQuickPrompts(String fieldType) {
    switch (fieldType) {
      case 'summary':
        return [
          'Write a summary for a software engineer with 5 years experience',
          'Write a summary for a fresh graduate',
          'Write a summary for a senior manager',
          'Write a summary for a data scientist',
          'Write a creative summary for a designer',
        ];
      case 'experience':
        return [
          'Write bullet points for a Flutter developer',
          'Write bullet points for a project manager',
          'Write bullet points for a sales executive',
          'Write bullet points for a teacher',
          'Write bullet points for a nurse',
        ];
      case 'education':
        return [
          'Describe computer science degree achievements',
          'Describe business administration coursework',
          'Describe engineering degree highlights',
        ];
      case 'skills':
        return [
          'Skills for a mobile developer',
          'Skills for an HR manager',
          'Skills for a business analyst',
          'Skills for a medical student',
        ];
      default:
        return ['Improve this content professionally'];
    }
  }
}