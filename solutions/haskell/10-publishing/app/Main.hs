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
import Options.Applicative
import Paths_yourhandle_slug (version)
import System.Exit (ExitCode (..), exitWith)
import System.IO
import Text.Slug

data Args = Args Options [Text]

argsParser :: Parser Args
argsParser =
  Args
    <$> optionsParser
    <*> many
      ( strArgument
          ( metavar "TEXT..."
              <> help "Text to slugify. Several arguments are joined with a space. Without any, each line of standard input is slugified."
          )
      )

optionsParser :: Parser Options
optionsParser = build <$> optional sep <*> optional maxLength <*> keepCase
  where
    build s m k = setKeepCase k . maybe id setMaxLength m . maybe id setSeparator s $ defaultOptions
    sep =
      option
        (eitherReader parseSeparator)
        (long "sep" <> short 's' <> metavar "CHAR" <> help "Separator (default: -)")
    maxLength =
      option auto (long "max" <> short 'm' <> metavar "N" <> help "Maximum length")
    keepCase =
      switch (long "keep-case" <> short 'k' <> help "Keep the original letter case")

-- | Validate with the library, so the CLI and the library agree on the rules.
parseSeparator :: String -> Either String Separator
parseSeparator [c] = first displayException (mkSeparator c)
parseSeparator _ = Left "the separator must be a single character"

parserInfo :: ParserInfo Args
parserInfo =
  info
    (argsParser <**> versionOption <**> helper)
    ( fullDesc
        <> progDesc "Turn text into clean, URL-friendly slugs."
        -- optparse-applicative exits with 1 on usage errors by default.
        <> failureCode 2
    )
  where
    versionOption =
      infoOption
        ("slug " ++ showVersion version)
        (long "version" <> short 'V' <> help "Print the version")

main :: IO ()
main = do
  -- Read and write UTF-8, whatever the locale says (it may be plain ASCII).
  setFileSystemEncoding utf8 -- command-line arguments
  mapM_ (`hSetEncoding` utf8) [stdin, stdout, stderr]
  Args options text <- execParser parserInfo
  run options text `catch` \err -> case ioe_type err of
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
