{-# LANGUAGE OverloadedStrings #-}

module Fruit.Orange
  ( Config(..)
  , Options(..)
  , parseConfig
  , run
  )
where

import Data.Aeson (Object, Value(..), (.:))
import Data.Aeson.Types (Parser)
import Data.Text (Text)
import Fruit.Types (UnknownKeyPolicy, Warning(..), parseUnknownKeyPolicy, warnUnknownKeys)

newtype Options = Options
  { seedless :: Bool
  }
  deriving (Eq, Show)

data Config = Config
  { color :: Text
  , segments :: Int
  , options :: Options
  }
  deriving (Eq, Show)

parseOptions :: UnknownKeyPolicy -> Object -> Parser (Options, [Warning])
parseOptions policy obj = do
  warnings <- warnUnknownKeys policy ["seedless"] obj
  seedless <- obj .: "seedless"
  pure (Options {seedless}, warnings)

parseConfig :: Object -> Parser (Config, [Warning])
parseConfig obj = do
  policy <- parseUnknownKeyPolicy obj
  warnings <- warnUnknownKeys policy ["kind", "color", "segments", "options", "unknown_key_policy"] obj
  color <- obj .: "color"
  segments <- obj .: "segments"
  optionsVal <- obj .: "options"
  case optionsVal of
    Object optionsObj -> do
      (options, optionWarnings) <- parseOptions policy optionsObj
      pure (Config {color, segments, options}, warnings <> optionWarnings)
    _ -> fail "options must be an object"

run :: Config -> IO ()
run config =
  putStrLn $ "Running orange logic with config: " <> show config
