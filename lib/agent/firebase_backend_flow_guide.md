# Flutter & Firebase Backend Integration Flow Guide

This guide describes the standard pattern to connect a Flutter UI to Firebase services (Firestore, Auth, etc.). All agents and developers should follow this flow to ensure clean separation of concerns, easy testing, and correct real-time data handling.

---

## Architecture Flow Overview

The diagram below shows how data flows through the application layers using Firebase (both for one-time fetches and real-time streams):

```mermaid
graph TD
    UI[1. UI Screen / Widget] -->|Triggers Event / Listens| BLoC[2. Feature BLoC]
    BLoC -->|Calls Method / Listens to Stream| Repo[3. Feature Repository]
    Repo -->|Uses Firebase SDK / References| FirebaseService[4. Firebase Service / SDK Wrapper]
    FirebaseService -->|Fetches / Streams Snapshots| Firestore[5. Firebase Cloud / Firestore]
    Firestore -->|Returns Document/Query Snapshots| FirebaseService
    FirebaseService -->|Returns Maps/Auth State| Repo
    Repo -->|Maps Snapshots to Dart Model| BLoC
    BLoC -->|Emits State / Updates UI| UI
```

---

## Step-by-Step Implementation Guide

### Step 1: Define Firebase Collections & Constants
Avoid hardcoding database path strings throughout the app. Group them in a constants file.

```dart
// lib/constants/firebase/firebase_constants.dart
class FirebaseCollections {
  static const String users = 'users';
  static const String flocks = 'flocks';
  static const String records = 'records';
}
```

### Step 2: Implement the Firebase Service (Optional but Recommended)
A Firebase Service wrapper decouples the Repository from direct Firebase SDK singleton dependencies, making unit testing and mocking trivial.

```dart
// lib/services/firebase/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore;

  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // Retrieve a stream of document snapshots for a collection
  Stream<QuerySnapshot<Map<String, dynamic>>> getCollectionStream(String collectionPath) {
    return _firestore.collection(collectionPath).snapshots();
  }

  // Add a document to a collection
  Future<DocumentReference<Map<String, dynamic>>> addDocument(
    String collectionPath,
    Map<String, dynamic> data,
  ) {
    return _firestore.collection(collectionPath).add(data);
  }
}
```

### Step 3: Implement the Repository
The Repository retrieves data from the Firebase service and maps the document snapshot maps directly to Dart Models.

```dart
// lib/repo/farm_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farm_made/services/firebase/firestore_service.dart';
import 'package:farm_made/models/flock_model.dart';
import 'package:farm_made/constants/firebase/firebase_constants.dart';

class FarmRepository {
  final FirestoreService _firestoreService;

  Repository({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService();

  // Expose a stream of mapped models for real-time updates
  Stream<List<FlockModel>> watchFlocks() {
    return _firestoreService
        .getCollectionStream(FirebaseCollections.flocks)
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return FlockModel.fromJson(doc.data(), doc.id);
          }).toList();
        });
  }

  // Create a new flock document
  Future<void> createFlock(FlockModel flock) async {
    try {
      await _firestoreService.addDocument(
        FirebaseCollections.flocks,
        flock.toJson(),
      );
    } catch (e) {
      throw Exception('Failed to save flock: $e');
    }
  }
}
```

---

## BLoC Pattern & Conventions

In this project, BLoCs are structured in a single folder containing three files: the BLoC, the Events, and the States. They use the `part` and `part of` directives to share access easily.

### 1. BLoC States (`_state.dart`)
We use a **single unified State class** with a `copyWith` method. This retains state parameters across different emissions.

```dart
// lib/screens/farm/farm_flock/bloc/farm_flock_state.dart
part of 'farm_flock_bloc.dart';

final class FarmFlockState {
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final List<FlockModel> flocks;

  FarmFlockState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.flocks = const [],
  });

  FarmFlockState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
    List<FlockModel>? flocks,
  }) {
    return FarmFlockState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage, // Reset or supply new error message
      flocks: flocks ?? this.flocks,
    );
  }
}
```

### 2. BLoC Events (`_event.dart`)
Events represent actions. For real-time updates, we have a trigger to start watching (`WatchFlocksStarted`) and an internal update event (`FlocksUpdated`) when the stream delivers fresh data.

```dart
// lib/screens/farm/farm_flock/bloc/farm_flock_event.dart
part of 'farm_flock_bloc.dart';

abstract class FarmFlockEvent {}

class WatchFlocksStarted extends FarmFlockEvent {}

class FlocksUpdated extends FarmFlockEvent {
  final List<FlockModel> flocks;
  FlocksUpdated(this.flocks);
}
```

### 3. BLoC Class (`_bloc.dart`)
Inject the Repository, register your event handlers, manage the `StreamSubscription` to prevent memory leaks, and emit state updates.

```dart
// lib/screens/farm/farm_flock/bloc/farm_flock_bloc.dart
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:farm_made/models/flock_model.dart';
import 'package:farm_made/repo/farm_repository.dart';

part 'farm_flock_event.dart';
part 'farm_flock_state.dart';

class FarmFlockBloc extends Bloc<FarmFlockEvent, FarmFlockState> {
  final FarmRepository _farmRepository;
  StreamSubscription<List<FlockModel>>? _flockSubscription;

  FarmFlockBloc({FarmRepository? farmRepository})
      : _farmRepository = farmRepository ?? FarmRepository(),
        super(FarmFlockState()) {
    on<WatchFlocksStarted>(_onWatchFlocksStarted);
    on<FlocksUpdated>(_onFlocksUpdated);
  }

  Future<void> _onWatchFlocksStarted(
    WatchFlocksStarted event,
    Emitter<FarmFlockState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    
    // Always cancel existing subscription before starting a new one
    await _flockSubscription?.cancel();
    
    _flockSubscription = _farmRepository.watchFlocks().listen(
      (flocks) => add(FlocksUpdated(flocks)),
      onError: (error) {
        emit(state.copyWith(isLoading: false, errorMessage: error.toString()));
      },
    );
  }

  void _onFlocksUpdated(
    FlocksUpdated event,
    Emitter<FarmFlockState> emit,
  ) {
    emit(state.copyWith(
      isLoading: false,
      flocks: event.flocks,
    ));
  }

  @override
  Future<void> close() {
    _flockSubscription?.cancel();
    return super.close();
  }
}
```

---

## UI Binding / Consumption

In your UI widget (e.g., `lib/screens/farm/farm_flock/farm_flock_screen.dart`), retrieve the BLoC and react to states using components like `BlocBuilder`.

```dart
// Start listening to the stream inside the UI/Widget Initialization
context.read<FarmFlockBloc>().add(WatchFlocksStarted());

// Render based on state updates
BlocBuilder<FarmFlockBloc, FarmFlockState>(
  builder: (context, state) {
    if (state.isLoading && state.flocks.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorMessage != null) {
      return Center(child: Text('Error: ${state.errorMessage}'));
    }

    return ListView.builder(
      itemCount: state.flocks.length,
      itemBuilder: (context, index) {
        final flock = state.flocks[index];
        return ListTile(
          title: Text(flock.flockName),
          subtitle: Text(flock.status),
        );
      },
    );
  },
);
```
