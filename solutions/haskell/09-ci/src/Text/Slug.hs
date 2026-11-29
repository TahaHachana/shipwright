-- |
-- Module      : Text.Slug
-- Description : Turn any text into a clean, URL-friendly slug
--
-- A slug is the readable part of a URL, like @hello-world@ in
-- @https:\/\/example.com\/blog\/hello-world@. 'slugify' transliterates a text
-- to ASCII, keeps its letters and digits, lowercases them, and joins the
-- words with dashes:
--
-- >>> slugify "  --Crème Brûlée!--  "
-- "creme-brulee"
--
-- For another separator, a maximum length, or to keep the letter case, use
-- 'slugifyWith' with options built from 'defaultOptions':
--
-- >>> let options sep = setMaxLength 9 (setSeparator sep defaultOptions)
-- >>> slugifyWith . options <$> mkSeparator '_' <*> pure "One Two Three"
-- Right "one_two"
--
-- The rules are those of the
-- [slug specification](https://tahahachana.github.io/shipwright/spec/slug.html).
module Text.Slug
  ( -- * Slugs
    slugify,
    slugifyWith,

    -- * Options
    Options,
    defaultOptions,
    setSeparator,
    setMaxLength,
    setKeepCase,

    -- * Separators
    Separator,
    mkSeparator,
    separatorChar,
    InvalidSeparator,
    rejectedSeparator,
  )
where

import Control.Exception (Exception (..))
import Data.Char (isAscii, isAsciiLower, isAsciiUpper, isDigit, isPunctuation, isSymbol)
import Data.Text (Text)
import Data.Text qualified as T
import Numeric.Natural (Natural)
import Text.Slug.Internal (truncateSlug)
import Text.Unidecode (unidecode)

-- $setup
-- >>> :set -XOverloadedStrings

-- | How 'slugifyWith' builds a slug. The constructor is hidden: start from
-- 'defaultOptions' and change it with the @set@ functions.
data Options = Options
  { optSeparator :: !Separator,
    optMaxLength :: !(Maybe Natural),
    optKeepCase :: !Bool
  }
  deriving (Eq, Show)

-- | Words separated by @-@, no maximum length, lowercase.
defaultOptions :: Options
defaultOptions =
  Options
    { optSeparator = Separator '-',
      optMaxLength = Nothing,
      optKeepCase = False
    }

-- | Use this separator between words.
setSeparator :: Separator -> Options -> Options
setSeparator sep options = options {optSeparator = sep}

-- | Limit the slug to this many characters. The slug is cut after the last
-- whole word that fits, or inside the first word if even that is too long.
setMaxLength :: Natural -> Options -> Options
setMaxLength n options = options {optMaxLength = Just n}

-- | Keep the original letter case ('True') or lowercase everything
-- ('False', the default).
setKeepCase :: Bool -> Options -> Options
setKeepCase keep options = options {optKeepCase = keep}

-- | A character that can separate words: ASCII punctuation, such as @-@,
-- @_@ or @.@. Build one with 'mkSeparator'.
newtype Separator = Separator Char
  deriving (Eq, Ord, Show)

-- | Check that a character can be a separator.
--
-- >>> mkSeparator '_'
-- Right (Separator '_')
-- >>> mkSeparator 'x'
-- Left (InvalidSeparator 'x')
mkSeparator :: Char -> Either InvalidSeparator Separator
mkSeparator c
  -- Data.Char calls $, +, <, =, >, ^, `, | and ~ symbols, not punctuation.
  | isAscii c && (isPunctuation c || isSymbol c) = Right (Separator c)
  | otherwise = Left (InvalidSeparator c)

-- | The character of a separator.
separatorChar :: Separator -> Char
separatorChar (Separator c) = c

-- | A character was rejected as a separator because it isn't ASCII
-- punctuation.
newtype InvalidSeparator = InvalidSeparator Char
  deriving (Eq, Show)

instance Exception InvalidSeparator where
  displayException (InvalidSeparator c) =
    "invalid separator " ++ show c ++ ": it must be an ASCII punctuation character"

-- | The character that was rejected.
rejectedSeparator :: InvalidSeparator -> Char
rejectedSeparator (InvalidSeparator c) = c

-- | 'slugifyWith' 'defaultOptions'.
--
-- >>> slugify "Don't Panic"
-- "don-t-panic"
slugify :: Text -> Text
slugify = slugifyWith defaultOptions

-- | Turn a text into a slug.
--
-- Non-ASCII letters are transliterated (@é@ becomes @e@, @ß@ becomes @ss@).
-- Characters without a transliteration separate words, like punctuation.
--
-- >>> slugifyWith (setKeepCase True defaultOptions) "Hello World"
-- "Hello-World"
slugifyWith :: Options -> Text -> Text
slugifyWith (Options (Separator sep) maxLength keepCase) =
  maybe id (truncateSlug sep) maxLength
    -- Lowercase last, when only ASCII is left: Data.Char.toLower also turns
    -- some non-ASCII letters into ASCII ones, such as the Kelvin sign into k.
    . (if keepCase then id else T.toLower)
    . T.intercalate (T.singleton sep)
    . filter (not . T.null)
    . T.split (not . isWordChar)
    . T.concatMap toAscii

-- | Transliterate one character to ASCII.
toAscii :: Char -> Text
toAscii c
  | isAscii c = T.singleton c
  | otherwise = case unidecode c of
      -- No transliteration (unidecode drops the character): make it separate
      -- words, as the specification requires.
      "" -> T.singleton ' '
      ascii -> T.pack ascii

-- | Words are made of ASCII letters and digits only.
isWordChar :: Char -> Bool
isWordChar c = isAsciiLower c || isAsciiUpper c || isDigit c
