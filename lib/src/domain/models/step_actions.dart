/// The actions that a survey knows. All others need an action handler.
abstract class StepActions {
  /// Goes to the next step.
  static const String next = 'action:next';

  /// Goes to the next step and does not record a result.
  static const String skip = 'action:skip';

  /// Submits the results, also when this is not the last step.
  static const String submit = 'action:submit';
}
