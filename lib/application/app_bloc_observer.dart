import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/utils/logger.dart';

class AppBlocObserver extends BlocObserver {
  @override
  void onEvent(Bloc bloc, Object? event) {
    dLog('Bloc event', {'bloc': bloc.runtimeType.toString(), 'event': event.runtimeType.toString()});
    super.onEvent(bloc, event);
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    dLog('Bloc change', {'bloc': bloc.runtimeType.toString(), 'current': change.currentState.runtimeType.toString(), 'next': change.nextState.runtimeType.toString()});
    super.onChange(bloc, change);
  }

  @override
  void onTransition(Bloc bloc, Transition transition) {
    dLog('Bloc transition', {
      'bloc': bloc.runtimeType.toString(),
      'event': transition.event.runtimeType.toString(),
      'current': transition.currentState.runtimeType.toString(),
      'next': transition.nextState.runtimeType.toString(),
    });
    super.onTransition(bloc, transition);
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    dLog('Bloc error', {'bloc': bloc.runtimeType.toString(), 'error': error.toString()});
    super.onError(bloc, error, stackTrace);
  }
}

