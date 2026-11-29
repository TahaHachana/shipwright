-- Runs the official spec vectors against the reader's library.
-- shipwright-verify runs it with `cabal exec runghc`, inside the reader's
-- project, so it only uses base, text and the library itself.
module Main (main) where

import Control.Monad (unless)
import Data.Char (chr, digitToInt, isDigit, isHexDigit)
import Data.Maybe (fromMaybe)
import qualified Data.Text as T
import System.Environment (getEnv, lookupEnv)
import System.Exit (exitFailure)
import System.IO
import Text.ParserCombinators.ReadP
import Text.Slug (defaultOptions, mkSeparator, setKeepCase, setMaxLength, setSeparator, slugifyWith)

data Json = JNull | JBool Bool | JNum Integer | JStr String | JArr [Json] | JObj [(String, Json)]

json :: ReadP Json
json = skipSpaces *> value <* skipSpaces
  where
    value =
      choice
        [ JNull <$ string "null",
          JBool True <$ string "true",
          JBool False <$ string "false",
          JNum . read <$> munch1 isDigit,
          JStr <$> str,
          JArr <$> between (char '[') (skipSpaces *> char ']') (sepBy json (char ',')),
          JObj <$> between (char '{') (skipSpaces *> char '}') (sepBy member (char ','))
        ]
    member = (,) <$> (skipSpaces *> str <* skipSpaces <* char ':') <*> json
    str = between (char '"') (char '"') (many (satisfy (`notElem` "\"\\") +++ (char '\\' *> escape)))
    escape =
      choice
        [ char '"',
          char '\\',
          char '/',
          '\n' <$ char 'n',
          '\t' <$ char 't',
          '\r' <$ char 'r',
          char 'u' *> (hex <$> count 4 (satisfy isHexDigit))
        ]
    hex = chr . foldl (\n d -> 16 * n + digitToInt d) 0

field :: String -> Json -> Maybe Json
field k (JObj kvs) = lookup k kvs
field _ _ = Nothing

text :: String -> Json -> String
text k o = case field k o of
  Just (JStr s) -> s
  _ -> error ("missing string field " ++ k)

flag :: String -> Json -> Bool
flag k o = case field k o of
  Just (JBool b) -> b
  _ -> False

main :: IO ()
main = do
  hSetEncoding stdout utf8
  path <- getEnv "SHIPWRIGHT_VECTORS"
  unicode <- (== Just "1") <$> lookupEnv "SHIPWRIGHT_UNICODE"
  source <- withFile path ReadMode $ \h -> hSetEncoding h utf8 >> hGetContents' h
  doc <- case [d | (d, "") <- readP_to_S json source] of
    [d] -> pure d
    _ -> fail ("could not parse " ++ path)
  let cases = [c | Just (JArr cs) <- [field "cases" doc], c <- cs, unicode || not (flag "unicode" c)]
      invalid = [s | Just (JArr ss) <- [field "invalid_separators" doc], JStr s <- ss]
      results = map run cases ++ map reject invalid
      failures = [msg | Just msg <- results]
  mapM_ (putStrLn . ("  FAIL " ++)) failures
  putStrLn (show (length results - length failures) ++ "/" ++ show (length results) ++ " spec cases pass")
  unless (null failures) exitFailure

run :: Json -> Maybe String
run c = case build of
  Left err -> Just (name ++ ": " ++ err)
  Right options
    | got == expected -> Nothing
    | otherwise -> Just (name ++ ": slugify " ++ show input ++ " gave " ++ show got ++ ", expected " ++ show expected)
    where
      got = T.unpack (slugifyWith options (T.pack input))
  where
    name = text "name" c
    input = text "input" c
    expected = text "expected" c
    opts = fromMaybe (JObj []) (field "options" c)
    build = do
      withSep <- case field "separator" opts of
        Just (JStr [s]) -> either (const (Left ("separator " ++ show s ++ " was rejected"))) (Right . setSeparator) (mkSeparator s)
        _ -> Right id
      let withMax = case field "max_len" opts of
            Just (JNum n) -> setMaxLength (fromInteger n)
            _ -> id
      Right (setKeepCase (flag "keep_case" opts) (withMax (withSep defaultOptions)))

reject :: String -> Maybe String
reject [c] | Left _ <- mkSeparator c = Nothing
reject s = Just ("separator " ++ show s ++ " should be rejected")
