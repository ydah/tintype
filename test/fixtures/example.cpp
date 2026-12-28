#include <iostream>

// Add two values of the same type
template <typename T>
constexpr T add(T a, T b) {
    return a + b;
}

int main() {
    std::cout << "sum = " << add<int>(20, 22) << '\n';
}
