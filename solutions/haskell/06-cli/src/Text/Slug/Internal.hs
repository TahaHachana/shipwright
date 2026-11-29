{-# LANGUAGE OverloadedStrings #-}

-- |
-- Module      : Text.Slug.Internal
-- Description : Implementation details of "Text.Slug"
--
-- __This module is not part of the public API.__ It is exposed for the tests,
-- and may change in any release without a major version bump. Use
-- "Text.Slug" instead.
module Text.Slug.Internal
  ( truncateSlug,
  )
where

import Data.Text (Text)
import qualified Data.Text as T
import Numeric.Natural (Natural)

-- $setup
-- >>> :set -XOverloadedStrings

-- | @truncateSlug sep n slug@ shortens @slug@, whose words are separated by
-- @sep@, to at most @n@ characters: it keeps as many whole words as fit, cuts
-- the first word if it alone is too long, and never ends with @sep@.
--
-- >>> truncateSlug '-' 8 "hello-world"
-- "hello"
truncateSlug :: Char -> Natural -> Text -> Text
truncateSlug sep maxLength slug
  | fromIntegral (T.length slug) <= maxLength = slug
  -- The character right after the cut is a separator: the cut is a word boundary.
  | T.index slug n == sep = cut
  | otherwise = case T.breakOnEnd (T.singleton sep) cut of
      -- No separator in the cut part: the first word alone is too long.
      ("", _) -> cut
      -- Keep the words before the last separator, without the separator.
      (wholeWords, _) -> T.dropEnd 1 wholeWords
  where
    -- Safe: maxLength is less than the slug's length, an Int.
    n = fromIntegral maxLength
    cut = T.take n slug
