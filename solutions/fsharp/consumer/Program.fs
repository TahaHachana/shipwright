// A tiny program that depends on our packaged library.
for title in [ "Hello, World!"; "Crème Brûlée: a recipe"; "F# 10 is here" ] do
    printfn "/blog/%s" (Slug.slugify title)
