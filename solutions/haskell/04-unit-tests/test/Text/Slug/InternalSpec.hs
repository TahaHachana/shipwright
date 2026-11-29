{-# LANGUAGE OverloadedStrings #-}

module Text.Slug.InternalSpec (spec) where

import Control.Monad (forM_)
import Test.Hspec
import Text.Slug.Internal (truncateSlug)

spec :: Spec
spec = describe "truncateSlug" $
  forM_
    [ ("hello-world", 11, "hello-world"),
      ("hello-world", 100, "hello-world"),
      ("hello-world", 10, "hello"),
      ("hello-world", 6, "hello"),
      ("hello-world", 5, "hello"),
      ("hello-world", 4, "hell"),
      ("a-b-c", 3, "a-b"),
      ("a-b-c", 4, "a-b"),
      ("hello", 0, ""),
      ("", 3, "")
    ]
    $ \(slug, n, expected) ->
      it ("cuts " ++ show slug ++ " to " ++ show n) $
        truncateSlug '-' n slug `shouldBe` expected
