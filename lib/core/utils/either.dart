typedef Either<L, R> = Object;

class Left<L> {
  final L value;
  const Left(this.value);
}

class Right<R> {
  final R value;
  const Right(this.value);
}