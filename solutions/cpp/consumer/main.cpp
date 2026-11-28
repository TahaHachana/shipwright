// A tiny program that depends on our packaged library.
#include <array>
#include <iostream>
#include <string_view>

#include <slug/slug.hpp>

int main() {
    constexpr std::array<std::string_view, 3> titles{"Hello, World!",
                                                     "Cr\xc3\xa8me Br\xc3\xbbl\xc3\xa9"
                                                     "e: a recipe",
                                                     "C++26 is here"};
    for (const auto title : titles) {
        std::cout << "/blog/" << slug::slugify(title) << '\n';
    }

    // An exception thrown inside the library, caught here.
    try {
        slug::Options{}.separator('x');
    } catch (const slug::InvalidSeparator &error) {
        std::cout << "caught: " << error.what() << '\n';
    }
}
