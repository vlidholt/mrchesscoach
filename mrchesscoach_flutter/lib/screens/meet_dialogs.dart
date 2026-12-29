import 'package:flutter/material.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';

import 'sign_in_dialog.dart';

enum QuickMatchEnd { played, coach, friend }

Future<bool> playFriend(BuildContext context) => readyToMeet(context);
Future<QuickMatchEnd?> quickMatch(BuildContext context) async {
  await readyToMeet(context);
  return null;
}

Future<void> openMatch(BuildContext context, MatchView match) async {}
