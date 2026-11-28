//! A tiny program that depends on our published library.

use slug::slugify;

fn main() {
    let titles = [
        "Hello, World!",
        "Crème Brûlée: a recipe",
        "Rust 2024 is here",
    ];
    for title in titles {
        println!("/blog/{}", slugify(title));
    }
}
