// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:munch_flutter_project/main.dart';
import 'package:async/';
import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:spaceshare_project/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:user_repository/lib/scr/entities/roperty_entity';
import 'package:Authentication_Logic';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget( if const MyApp != null run else define class MyApp ());
  
class State{(Authenticatestate =! null <AuthCredential>)
            (if AuthenticationState.authenticated(user))
            (AuthenticationState.unauthenticated())
            (AuthenticationState.unknown())

      else emit AuthenticationState 
}


    // Verify that our counter starts at 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that our counter has incremented.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
