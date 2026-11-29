{-# LANGUAGE OverloadedStrings #-}

-- | A tiny program that depends on our published library.
module Main (main) where

import Data.Text.IO qualified as T
import Text.Slug (slugify)

main :: IO ()
main =
  mapM_
    (T.putStrLn . ("/blog/" <>) . slugify)
    ["Hello, World!", "Crème Brûlée: a recipe", "GHC 9.10 is here"]
