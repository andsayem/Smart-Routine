class Quote {
  final String text;
  final String author;

  Quote({required this.text, required this.author});

  static final List<Quote> list = [
    Quote(
      text: "Your focus determines your reality.",
      author: "Qui-Gon Jinn",
    ),
    Quote(
      text: "The secret of your future is hidden in your daily routine.",
      author: "Mike Murdock",
    ),
    Quote(
      text: "Habits change into character.",
      author: "Ovid",
    ),
    Quote(
      text: "You will never change your life until you change something you do daily.",
      author: "John C. Maxwell",
    ),
    Quote(
      text: "We are what we repeatedly do. Excellence, then, is not an act, but a habit.",
      author: "Aristotle",
    ),
    Quote(
      text: "A daily routine is not a prison. It's a structure that sets you free.",
      author: "Unknown",
    ),
    Quote(
      text: "Don't wish it were easier. Wish you were better.",
      author: "Jim Rohn",
    ),
    Quote(
      text: "Motivation is what gets you started. Habit is what keeps you going.",
      author: "Jim Ryun",
    ),
    Quote(
      text: "Small daily improvements over time lead to stunning results.",
      author: "Robin Sharma",
    ),
    Quote(
      text: "Great things are done by a series of small things brought together.",
      author: "Vincent Van Gogh",
    ),
    Quote(
      text: "Atomic habits yield compounding interest in self-improvement.",
      author: "James Clear",
    ),
  ];

  static Quote getDailyQuote() {
    final now = DateTime.now();
    // Daily index rotating over the size of the list
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    return list[dayOfYear % list.length];
  }
}
