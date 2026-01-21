# Realtime Product Marketplace with Live Chat Support

A production-ready Flutter application demonstrating **Clean Architecture**, **BLoC State Management**, **Real-time Communication**, and modern Flutter development practices.

## 📱 Screenshots

The app includes:
- Product List with infinite scroll
- Real-time product status updates
- Live chat with customer support

## 🏗 Architecture Overview

This project follows **Clean Architecture** principles, separating concerns into distinct layers:

```
lib/
├── core/                          # Shared utilities & infrastructure
│   ├── constants/                 # App-wide constants
│   ├── di/                        # Dependency Injection setup
│   ├── error/                     # Error handling (Failures & Exceptions)
│   ├── network/                   # HTTP client (Dio)
│   ├── socket/                    # WebSocket client
│   ├── usecases/                  # Base usecase interface
│   └── utils/                     # Utilities (Debouncer, Extensions)
│
├── features/                      # Feature modules
│   ├── product/                   # Product feature
│   │   ├── data/                  # Data layer
│   │   │   ├── datasources/       # Remote & local data sources
│   │   │   ├── models/            # Data models (JSON serialization)
│   │   │   └── repositories/      # Repository implementations
│   │   ├── domain/                # Domain layer
│   │   │   ├── entities/          # Business objects
│   │   │   ├── repositories/      # Repository interfaces
│   │   │   └── usecases/          # Business logic
│   │   └── presentation/          # Presentation layer
│   │       ├── bloc/              # BLoC (state management)
│   │       ├── pages/             # Screen widgets
│   │       └── widgets/           # Reusable UI components
│   │
│   └── chat/                      # Chat feature (same structure)
│
├── app.dart                       # App widget configuration
├── app_router.dart                # Navigation routing
└── main.dart                      # Entry point
```

### Why Clean Architecture?

1. **Separation of Concerns**: Each layer has a specific responsibility
2. **Testability**: Business logic is isolated and easy to test
3. **Maintainability**: Changes in one layer don't affect others
4. **Scalability**: Easy to add new features without affecting existing code
5. **Framework Independence**: Business logic doesn't depend on Flutter

## 🔄 Data Flow with BLoC

```
┌─────────────────────────────────────────────────────────────────┐
│                         UI LAYER                                 │
│  ┌───────────────┐     ┌───────────────┐     ┌──────────────┐  │
│  │     Page      │────▶│     BLoC      │────▶│    Widget    │  │
│  │   (Events)    │     │   (States)    │     │   (Render)   │  │
│  └───────────────┘     └───────────────┘     └──────────────┘  │
└─────────────────────────────────────────────────────────────────┘
          │                      │
          │                      │ Uses
          ▼                      ▼
┌─────────────────────────────────────────────────────────────────┐
│                       DOMAIN LAYER                               │
│  ┌───────────────┐     ┌───────────────┐     ┌──────────────┐  │
│  │   Use Case    │────▶│  Repository   │────▶│   Entity     │  │
│  │  (Business)   │     │  (Interface)  │     │   (Model)    │  │
│  └───────────────┘     └───────────────┘     └──────────────┘  │
└─────────────────────────────────────────────────────────────────┘
          │                      │
          │                      │ Implements
          ▼                      ▼
┌─────────────────────────────────────────────────────────────────┐
│                        DATA LAYER                                │
│  ┌───────────────┐     ┌───────────────┐     ┌──────────────┐  │
│  │  Repository   │────▶│  DataSource   │────▶│    Model     │  │
│  │    (Impl)     │     │ (Remote/Local)│     │   (JSON)     │  │
│  └───────────────┘     └───────────────┘     └──────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

### BLoC Pattern Explained

**Events** → User actions or system events that trigger state changes
**States** → Immutable representations of the UI at a point in time
**BLoC** → Business Logic Component that transforms events into states

```dart
// Event: User action
class FetchProducts extends ProductEvent {}

// State: UI representation
class ProductState {
  final ProductStatus status;
  final List<Product> products;
  final bool hasReachedMax;
}

// BLoC: Transforms events to states
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  Future<void> _onFetchProducts(event, emit) async {
    emit(state.copyWith(status: ProductStatus.loading));
    final result = await getProductsUseCase(params);
    result.fold(
      (failure) => emit(state.copyWith(status: ProductStatus.error)),
      (products) => emit(state.copyWith(status: ProductStatus.loaded, products: products)),
    );
  }
}
```

## 🔍 Feature: Debounce Search

### What is Debounce?

Debounce delays the execution of a function until a specified time has passed since the last call. This prevents excessive API calls during rapid user input.

### Implementation

```dart
// In ProductBloc - Using RxDart debounceTime transformer
on<SearchProducts>(
  _onSearchProducts,
  transformer: debounce(const Duration(milliseconds: 500)),
);

// Event transformer
EventTransformer<E> debounce<E>(Duration duration) {
  return (events, mapper) => events.debounceTime(duration).flatMap(mapper);
}
```

### Flow Diagram

```
User Types: "s" → "sh" → "sho" → "shoe" → "shoes"
            │      │      │       │        │
            ▼      ▼      ▼       ▼        ▼
Events:    [E1]   [E2]   [E3]    [E4]     [E5]
            │      │      │       │        │
            └──────┴──────┴───────┴────────┘
                          │
                   (500ms debounce)
                          │
                          ▼
                    Only [E5] triggers API call
                          │
                          ▼
                    Search "shoes"
```

### Why Debounce?

1. **Reduces API Calls**: Only one call instead of 5
2. **Better Performance**: Less network traffic
3. **Cost Savings**: Fewer server requests
4. **Better UX**: No flickering results

## 📜 Feature: Infinite Scroll & Cluster Fetch

### What is Infinite Scroll?

Loads data incrementally as the user scrolls, providing a seamless browsing experience.

### What is Cluster Fetch?

Instead of fetching items one by one, we fetch them in batches (clusters) for efficiency.

### Implementation

```dart
// ScrollController listens for scroll position
_scrollController.addListener(() {
  if (_isBottom) {
    context.read<ProductBloc>().add(const LoadMoreProducts());
  }
});

// Check if near bottom (80% threshold)
bool get _isBottom {
  final maxScroll = _scrollController.position.maxScrollExtent;
  final currentScroll = _scrollController.offset;
  return currentScroll >= (maxScroll * 0.8);
}
```

### State Management

```dart
class ProductState {
  final List<Product> products;    // Accumulated products
  final bool hasReachedMax;        // No more items flag
  final int currentPage;           // Current page number
}

// Load more appends to existing list
emit(state.copyWith(
  products: [...state.products, ...newProducts],  // Cluster append
  currentPage: nextPage,
  hasReachedMax: !hasNextPage,
));
```

### Flow Diagram

```
Initial Load (Page 1):
┌─────────────────────────────────────────┐
│ Product 1  │ Product 2  │ Product 3     │  ← Cluster 1 (20 items)
│ Product 4  │ Product 5  │ Product 6     │
│ ...        │ ...        │ Product 20    │
└─────────────────────────────────────────┘
                    │
                    ▼ User scrolls to 80%
                    │
┌─────────────────────────────────────────┐
│ Product 1  │ Product 2  │ Product 3     │
│ ...        │ ...        │ Product 20    │
│ Product 21 │ Product 22 │ Product 23    │  ← Cluster 2 appended
│ ...        │ ...        │ Product 40    │
└─────────────────────────────────────────┘
```

## 🔴 Feature: Real-time Product Status (Stream)

### What is a Stream?

A Stream is a sequence of asynchronous events. It allows us to receive data over time without polling.

### Implementation

```dart
// Data Source: Emits status updates
class ProductStatusStreamDataSource {
  final _statusController = StreamController<ProductStatusUpdate>.broadcast();
  
  Stream<ProductStatusUpdate> get statusStream => _statusController.stream;
  
  void _emitRandomUpdate() {
    _statusController.add(ProductStatusUpdate(
      productId: productId,
      isAvailable: newStatus,
      updatedAt: DateTime.now(),
    ));
  }
}

// BLoC: Subscribes to stream
_statusSubscription = productRepository.getProductStatusStream().listen(
  (update) => add(UpdateProductStatus(...)),
);
```

### Flow Diagram

```
┌─────────────────┐
│   Data Source   │
│   (Stream)      │
└────────┬────────┘
         │ Emits ProductStatusUpdate
         ▼
┌─────────────────┐
│   Repository    │
│   (Transforms)  │
└────────┬────────┘
         │ Stream<ProductStatusUpdate>
         ▼
┌─────────────────┐
│     BLoC        │
│   (Listens)     │
│                 │
│ Adds Event:     │
│ UpdateProduct   │
│ Status          │
└────────┬────────┘
         │ Emits new ProductState
         ▼
┌─────────────────┐
│       UI        │
│   (Rebuilds)    │
│                 │
│ Product card    │
│ shows new       │
│ status          │
└─────────────────┘
```

## 💬 Feature: Live Chat (Socket + Stream)

### Architecture

```dart
// Socket Client: Manages WebSocket connection
class SocketClient {
  WebSocketChannel? _channel;
  final _messageController = StreamController<dynamic>.broadcast();
  
  Future<void> connect() async {
    _channel = WebSocketChannel.connect(Uri.parse(_url));
    _channel!.stream.listen((message) {
      _messageController.add(message);  // Forward to stream
    });
  }
  
  void sendMessage(dynamic message) {
    _channel!.sink.add(message);
  }
}
```

### BLoC Flow

```dart
class ChatBloc extends Bloc<ChatEvent, ChatState> {
  // Connect and subscribe to messages
  Future<void> _onConnectChat(event, emit) async {
    await connectChatUseCase(NoParams());
    _subscribeToMessages();
  }
  
  void _subscribeToMessages() {
    _messageSubscription = getMessagesStreamUseCase().listen(
      (message) => add(MessageReceived(message)),
    );
  }
  
  // Send message (optimistic update)
  Future<void> _onSendMessage(event, emit) async {
    // Add to local list immediately
    emit(state.copyWith(messages: [...state.messages, message]));
    // Then send through socket
    await sendMessageUseCase(message);
  }
}
```

### Flow Diagram

```
┌────────────────────────────────────────────────────────────────┐
│                         CLIENT                                  │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐ │
│  │    UI    │◀───│   BLoC   │◀───│Repository│◀───│  Socket  │ │
│  │          │    │          │    │          │    │  Client  │ │
│  └──────────┘    └──────────┘    └──────────┘    └──────────┘ │
│       │               │                               │        │
│       │ User types    │ SendMessage                   │        │
│       │ message       │ event                         │        │
│       ▼               ▼                               ▼        │
│  ┌──────────┐    ┌──────────┐                    ┌──────────┐ │
│  │  Input   │───▶│ Optimist │───────────────────▶│  Send    │ │
│  │  Field   │    │ Update   │                    │ Message  │ │
│  └──────────┘    └──────────┘                    └──────────┘ │
└────────────────────────────────────────────────────────────────┘
                                                        │
                                                        │ WebSocket
                                                        ▼
┌────────────────────────────────────────────────────────────────┐
│                         SERVER                                  │
│                    ┌──────────────┐                             │
│                    │   Process    │                             │
│                    │   Message    │                             │
│                    └──────────────┘                             │
│                           │                                     │
│                           │ Broadcast response                  │
│                           ▼                                     │
└────────────────────────────────────────────────────────────────┘
                            │
                            │ WebSocket
                            ▼
┌────────────────────────────────────────────────────────────────┐
│                         CLIENT                                  │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐ │
│  │    UI    │◀───│   BLoC   │◀───│  Stream  │◀───│  Socket  │ │
│  │ Updates  │    │ Message  │    │ Listener │    │ Receives │ │
│  │          │    │ Received │    │          │    │          │ │
│  └──────────┘    └──────────┘    └──────────┘    └──────────┘ │
└────────────────────────────────────────────────────────────────┘
```

## 🔧 Dependency Injection

We use **GetIt** for dependency injection, providing:
- Singleton services (NetworkClient, SocketClient)
- Factory instances (BLoCs - new instance per widget)

```dart
// Registration
sl.registerLazySingleton<NetworkClient>(() => NetworkClient());
sl.registerFactory(() => ProductBloc(getProductsUseCase: sl(), ...));

// Usage
BlocProvider(
  create: (context) => sl<ProductBloc>(),
  child: ProductListPage(),
)
```

## 📦 Dependencies

```yaml
dependencies:
  flutter_bloc: ^9.0.0      # State management
  equatable: ^2.0.7         # Value equality
  get_it: ^8.0.3            # Dependency injection
  dio: ^5.8.0               # HTTP client
  web_socket_channel: ^3.0.2 # WebSocket
  dartz: ^0.10.1            # Functional programming (Either)
  rxdart: ^0.28.0           # Stream utilities (debounce)
  uuid: ^4.5.1              # Unique IDs
```

## 🚀 Getting Started

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd realtime_marketplace_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## 📝 Key Interview Talking Points

### Clean Architecture
- "I structured the app using Clean Architecture to separate concerns into Data, Domain, and Presentation layers."
- "The Domain layer contains business logic and is framework-independent."
- "Dependencies point inward - Presentation depends on Domain, Domain doesn't know about Presentation."

### BLoC Pattern
- "I chose BLoC for predictable state management with clear separation between UI and business logic."
- "Events represent user actions, States represent UI at a point in time."
- "BLoC transformers allow me to implement debounce and throttle easily."

### Debounce
- "Debounce prevents excessive API calls during search by waiting 500ms after the last keystroke."
- "This is crucial for performance and cost optimization in production apps."

### Infinite Scroll
- "I implemented infinite scroll with cluster fetch - loading 20 items at a time."
- "The ScrollController triggers loading when the user reaches 80% of the list."
- "hasReachedMax prevents unnecessary API calls when all data is loaded."

### Streams
- "I used Streams for real-time product status updates."
- "The BLoC subscribes to the stream and transforms updates into state changes."
- "StreamController.broadcast allows multiple listeners."

### WebSocket
- "Live chat uses WebSocket for bidirectional real-time communication."
- "I implemented reconnection logic with exponential backoff."
- "Messages are handled as a stream, making the UI reactive to new messages."

## 🧪 Testing Considerations

The architecture supports easy testing:
- **Unit Tests**: Test UseCases and BLoCs in isolation
- **Widget Tests**: Test UI components with mock BLoCs
- **Integration Tests**: Test full user flows

```dart
// Example: Testing ProductBloc
test('emits loading then loaded when FetchProducts succeeds', () {
  when(mockGetProducts(any)).thenAnswer((_) async => Right(mockProducts));
  
  blocTest<ProductBloc, ProductState>(
    'fetches products',
    build: () => productBloc,
    act: (bloc) => bloc.add(const FetchProducts()),
    expect: () => [
      const ProductState(status: ProductStatus.loading),
      ProductState(status: ProductStatus.loaded, products: mockProducts),
    ],
  );
});
```

## 📄 License

This project is created for educational and interview demonstration purposes.