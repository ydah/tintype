from functools import cache

# Cache each result to avoid repeated calls
@cache
def fib(n: int) -> int:
    """Return the nth Fibonacci number."""
    if n < 2:
        return n
    return fib(n - 1) + fib(n - 2)

print(f"fib(10) = {fib(10)}")
