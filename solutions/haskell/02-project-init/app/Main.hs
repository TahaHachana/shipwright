module Main (main) where

import qualified Text.Slug (someFunc)

main :: IO ()
main = do
  putStrLn "Hello, Haskell!"
  Text.Slug.someFunc
