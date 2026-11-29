-- | The @slug@ command-line tool.
module Main (main) where

import Control.Exception (catch, displayException)
import Data.Bifunctor (first)
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.IO qualified as T
import Data.Version (showVersion)
import GHC.IO.Encoding (setFileSystemEncoding)
import GHC.IO.Exception (IOErrorType (ResourceVanished), IOException (..))
import Numeric.Natural (Natural)
import Options.Applicative
import Paths_yourhandle_slug (version)
import System.Environment (lookupEnv)
import System.Exit (ExitCode (..), exitWith)
import System.IO
import Text.Read (readMaybe)
import Text.Slug

-- | The command line. Options that can also come from the environment are
-- 'Maybe's: Nothing means the flag wasn't given.
data Args = Args
  { argSeparator :: Maybe Separator,
    argMaxLength :: Maybe Natural,
    argKeepCase :: Bool,
    argText :: [Text]
  }

argsParser :: Parser Args
argsParser =
  Args
    <$> optional
      ( option
          (eitherReader parseSeparator)
          (long "sep" <> short 's' <> metavar "CHAR" <> help "Separator (default: $SLUG_SEP, or -)")
      )
    <*> optional
      ( option
          (eitherReader parseMaxLength)
          (long "max" <> short 'm' <> metavar "N" <> help "Maximum length (default: $SLUG_MAX)")
      )
    <*> switch (long "keep-case" <> short 'k' <> help "Keep the original letter case")
    <*> many
      ( strArgument
          ( metavar "TEXT..."
              <> help "Text to slugify. Several arguments are joined with a space. Without any, each line of standard input is slugified."
          )
      )

-- | Validate with the library, so the CLI and the library agree on the rules.
parseSeparator :: String -> Either String Separator
parseSeparator [c] = first displayException (mkSeparator c)
parseSeparator _ = Left "the separator must be a single character"

parseMaxLength :: String -> Either String Natural
parseMaxLength s = maybe (Left "expected a non-negative integer") Right (readMaybe s)

parserInfo :: ParserInfo Args
parserInfo =
  info
    (argsParser <**> versionOption <**> helper)
    ( fullDesc
        <> progDesc "Turn text into clean, URL-friendly slugs."
        <> footer "Environment: SLUG_SEP and SLUG_MAX set defaults for --sep and --max."
        -- optparse-applicative exits with 1 on usage errors by default.
        <> failureCode 2
    )
  where
    versionOption =
      infoOption
        ("slug " ++ showVersion version)
        (long "version" <> short 'V' <> help "Print the version")

-- | A default from the environment, used only when the flag is missing.
-- An empty variable counts as unset.
fromEnv :: String -> (String -> Either String a) -> Maybe a -> IO (Maybe a)
fromEnv _ _ (Just given) = pure (Just given)
fromEnv name parse Nothing = do
  var <- lookupEnv name
  case var of
    Nothing -> pure Nothing
    Just "" -> pure Nothing
    Just s -> case parse s of
      Right a -> pure (Just a)
      Left err -> do
        hPutStrLn stderr ("slug: invalid " ++ name ++ " " ++ show s ++ ": " ++ err)
        exitWith (ExitFailure 2)

main :: IO ()
main = do
  -- Read and write UTF-8, whatever the locale says (it may be plain ASCII).
  setFileSystemEncoding utf8 -- command-line arguments
  mapM_ (`hSetEncoding` utf8) [stdin, stdout, stderr]
  args <- execParser parserInfo
  sep <- fromEnv "SLUG_SEP" parseSeparator (argSeparator args)
  maxLength <- fromEnv "SLUG_MAX" parseMaxLength (argMaxLength args)
  let options =
        setKeepCase (argKeepCase args)
          . maybe id setMaxLength maxLength
          . maybe id setSeparator sep
          $ defaultOptions
  run options (argText args) `catch` \err -> case ioe_type err of
    -- The reader went away, as in `slug < big.txt | head -n 1`: not an error.
    ResourceVanished -> pure ()
    _ -> do
      hPutStrLn stderr ("slug: " ++ displayException err)
      exitWith (ExitFailure 1)

run :: Options -> [Text] -> IO ()
run options text = do
  case text of
    [] -> slugifyLines
    _ -> T.putStrLn (slugifyWith options (T.unwords text))
  -- Flush here, so that write errors are caught above.
  hFlush stdout
  where
    slugifyLines = do
      eof <- isEOF
      if eof
        then pure ()
        else do
          T.getLine >>= T.putStrLn . slugifyWith options
          slugifyLines
