-- Runs the >>> examples in the library's Haddock comments.
module Main (main) where

import System.Environment (getArgs)
import Test.DocTest (mainFromCabal)

main :: IO ()
main = mainFromCabal "yourhandle-slug" =<< getArgs
