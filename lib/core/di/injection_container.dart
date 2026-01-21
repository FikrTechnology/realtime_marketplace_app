import 'package:get_it/get_it.dart';

import '../network/network_client.dart';
import '../socket/socket_client.dart';
import '../constants/api_constants.dart';
import '../../features/product/data/datasources/product_remote_datasource.dart';
import '../../features/product/data/datasources/product_status_stream_datasource.dart';
import '../../features/product/data/repositories/product_repository_impl.dart';
import '../../features/product/domain/repositories/product_repository.dart';
import '../../features/product/domain/usecases/get_products_usecase.dart';
import '../../features/product/domain/usecases/search_products_usecase.dart';
import '../../features/product/presentation/bloc/product_bloc.dart';
import '../../features/chat/data/datasources/chat_socket_datasource.dart';
import '../../features/chat/data/repositories/chat_repository_impl.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/domain/usecases/connect_chat_usecase.dart';
import '../../features/chat/domain/usecases/send_message_usecase.dart';
import '../../features/chat/domain/usecases/get_messages_stream_usecase.dart';
import '../../features/chat/domain/usecases/disconnect_chat_usecase.dart';
import '../../features/chat/presentation/bloc/chat_bloc.dart';

/// Global service locator instance
final sl = GetIt.instance;

/// Initialize all dependencies
/// This is called at app startup before runApp()
Future<void> initializeDependencies() async {
  // ==================== Core ====================
  
  // Network Client
  sl.registerLazySingleton<NetworkClient>(() => NetworkClient());
  
  // Socket Client for Chat
  sl.registerLazySingleton<SocketClient>(
    () => SocketClient(ApiConstants.webSocketUrl),
  );

  // ==================== Product Feature ====================
  
  // Data Sources
  sl.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductRemoteDataSourceImpl(networkClient: sl()),
  );
  
  sl.registerLazySingleton<ProductStatusStreamDataSource>(
    () => ProductStatusStreamDataSourceImpl(),
  );

  // Repository
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(
      remoteDataSource: sl(),
      statusStreamDataSource: sl(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton(() => GetProductsUseCase(sl()));
  sl.registerLazySingleton(() => SearchProductsUseCase(sl()));

  // BLoC
  sl.registerFactory(
    () => ProductBloc(
      getProductsUseCase: sl(),
      searchProductsUseCase: sl(),
      productRepository: sl(),
    ),
  );

  // ==================== Chat Feature ====================
  
  // Data Sources
  sl.registerLazySingleton<ChatSocketDataSource>(
    () => ChatSocketDataSourceImpl(socketClient: sl()),
  );

  // Repository
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(socketDataSource: sl()),
  );

  // Use Cases
  sl.registerLazySingleton(() => ConnectChatUseCase(sl()));
  sl.registerLazySingleton(() => SendMessageUseCase(sl()));
  sl.registerLazySingleton(() => GetMessagesStreamUseCase(sl()));
  sl.registerLazySingleton(() => DisconnectChatUseCase(sl()));

  // BLoC
  sl.registerFactory(
    () => ChatBloc(
      connectChatUseCase: sl(),
      sendMessageUseCase: sl(),
      getMessagesStreamUseCase: sl(),
      disconnectChatUseCase: sl(),
    ),
  );
}
