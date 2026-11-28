"""A tiny program that depends on our published library."""

from slug import slugify

for title in ["Hello, World!", "Crème Brûlée: a recipe", "Python 3.15 is here"]:
    print(f"/blog/{slugify(title)}")
