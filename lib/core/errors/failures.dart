abstract class Failure {
  final String message;
  const Failure(this.message);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server response error. Please try again later.']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Network connectivity issues. Please check your internet connection.']);
}

class InvalidUrlFailure extends Failure {
  const InvalidUrlFailure([super.message = 'Invalid URL format. Please enter a valid website link.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Local storage cache operation failed.']);
}
