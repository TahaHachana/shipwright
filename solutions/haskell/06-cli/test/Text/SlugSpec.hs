{-# LANGUAGE OverloadedStrings #-}

module Text.SlugSpec (spec) where

import Control.Exception (displayException)
import Data.Either (isLeft)
import qualified Data.Text as T
import Test.Hspec
import Test.QuickCheck
import Text.Slug

spec :: Spec
spec = do
  describe "slugify" $ do
    it "joins words with a dash" $
      slugify "a b" `shouldBe` "a-b"

    it "transliterates non-ASCII letters" $
      slugify "Crème Brûlée" `shouldBe` "creme-brulee"

    it "separates words at characters without a transliteration" $
      slugify "a\x65E5\&b" `shouldBe` "a-b" -- 日 is dropped by unidecode

    it "doesn't lowercase non-ASCII letters into ASCII ones" $
      slugify "\x212A" `shouldBe` "" -- KELVIN SIGN, whose lowercase is 'k'

  describe "mkSeparator" $ do
    it "accepts every ASCII punctuation character" $
      mapM_ (\c -> separatorChar <$> mkSeparator c `shouldBe` Right c) asciiPunctuation

    it "rejects letters, digits, whitespace and non-ASCII characters" $
      mapM_ (\c -> mkSeparator c `shouldSatisfy` isLeft) ("aZ0 \t\n\233\8212" :: String)

    it "names the rejected character" $
      case mkSeparator 'x' of
        Left err -> do
          rejectedSeparator err `shouldBe` 'x'
          displayException err `shouldContain` "'x'"
        Right _ -> expectationFailure "'x' was accepted"

  describe "properties" $ do
    it "only produces lowercase ASCII letters, digits and dashes" $
      property $ \s ->
        T.all (`elem` ['a' .. 'z'] ++ ['0' .. '9'] ++ "-") (slugify (T.pack s))

    it "never starts or ends with a dash, or has two in a row" $
      property $ \s ->
        let slug = slugify (T.pack s)
         in not ("-" `T.isPrefixOf` slug || "-" `T.isSuffixOf` slug || "--" `T.isInfixOf` slug)

    it "is idempotent" $
      property $ \s ->
        let slug = slugify (T.pack s) in slugify slug === slug

    it "respects the maximum length" $
      property $ \s (NonNegative n) ->
        T.length (slugifyWith (setMaxLength (fromIntegral n) defaultOptions) (T.pack s)) <= n

asciiPunctuation :: String
asciiPunctuation = "!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~"
