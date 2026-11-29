{-# LANGUAGE OverloadedStrings #-}

-- | The shared test vectors from the slug specification, in test/data.
module VectorsSpec (spec) where

import Control.Exception (displayException)
import Control.Monad (forM_, unless)
import Data.Aeson (FromJSON (..), eitherDecodeFileStrict, withObject, (.!=), (.:), (.:?))
import Data.Either (isLeft)
import Data.Text (Text)
import qualified Data.Text as T
import Test.Hspec
import Text.Slug

data Vectors = Vectors
  { cases :: [Case],
    invalidSeparators :: [Text]
  }

data Case = Case
  { name :: String,
    input :: Text,
    options :: Options,
    expected :: Text,
    unicode :: Bool
  }

instance FromJSON Vectors where
  parseJSON = withObject "vectors" $ \o ->
    Vectors <$> o .: "cases" <*> o .: "invalid_separators"

instance FromJSON Case where
  parseJSON = withObject "case" $ \o ->
    Case
      <$> o .: "name"
      <*> o .: "input"
      <*> (maybe (pure defaultOptions) parseOptions =<< o .:? "options")
      <*> o .: "expected"
      <*> o .:? "unicode" .!= False
    where
      parseOptions = withObject "options" $ \o -> do
        sep <- traverse (either (fail . displayException) pure . mkSeparator) =<< o .:? "separator"
        maxLength <- o .:? "max_len"
        keepCase <- o .:? "keep_case" .!= False
        pure
          . setKeepCase keepCase
          . maybe id setMaxLength maxLength
          . maybe id setSeparator sep
          $ defaultOptions

spec :: Spec
spec = do
  -- cabal runs the tests from the package's directory.
  vectors <- runIO (either fail pure =<< eitherDecodeFileStrict "test/data/vectors.json")

  describe "spec vectors" $
    forM_ (cases vectors) $ \c ->
      -- Transliteration arrives in stage 5.
      unless (unicode c) $
        it (name c) $
          slugifyWith (options c) (input c) `shouldBe` expected c

  describe "invalid separators" $
    forM_ (invalidSeparators vectors) $ \s ->
      it ("rejects " ++ show s) $
        case T.unpack s of
          [c] -> mkSeparator c `shouldSatisfy` isLeft
          _ -> expectationFailure "expected a single character"
