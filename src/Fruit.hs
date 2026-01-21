{-# LANGUAGE OverloadedStrings #-}

module Fruit
  ( FruitConfig(..)
  , parseFruitConfig
  , runFruit
  , Warning(..)
  )
where

import Data.Aeson (Value(..), (.:))
import Data.Aeson.Types (Parser)
import Data.Text (Text)
import qualified Fruit.Apple as Apple
import qualified Fruit.Banana as Banana
import qualified Fruit.Orange as Orange
import Fruit.Types (Warning(..))

data FruitConfig
  = AppleConfig Apple.Config
  | BananaConfig Banana.Config
  | OrangeConfig Orange.Config
  deriving (Eq, Show)

parseFruitConfig :: Value -> Parser (FruitConfig, [Warning])
parseFruitConfig (Object obj) = do
  kind <- obj .: "kind"
  case (kind :: Text) of
    "apple" -> do
      (config, warnings) <- Apple.parseConfig obj
      pure (AppleConfig config, warnings)
    "banana" -> do
      (config, warnings) <- Banana.parseConfig obj
      pure (BananaConfig config, warnings)
    "orange" -> do
      (config, warnings) <- Orange.parseConfig obj
      pure (OrangeConfig config, warnings)
    _ -> fail "Unsupported fruit kind"
parseFruitConfig _ = fail "fruit must be an object"

runFruit :: FruitConfig -> IO ()
runFruit config =
  case config of
    AppleConfig apple -> Apple.run apple
    BananaConfig banana -> Banana.run banana
    OrangeConfig orange -> Orange.run orange
