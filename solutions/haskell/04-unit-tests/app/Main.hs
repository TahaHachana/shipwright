{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

import qualified Data.Text.IO as T
import Text.Slug (slugify)

-- A placeholder until the command-line tool in stage 6.
main :: IO ()
main = T.putStrLn (slugify "Hello from slug!")
