module Main where

import Core (AppConfig(..), loadConfig)
import Fruit (runFruit)
import System.Environment (getArgs)

main :: IO ()
main = do
  args <- getArgs
  case args of
    [path] -> do
      result <- loadConfig path
      case result of
        Left err ->
          putStrLn $ "Failed to load config: " <> err
        Right (config, warnings) -> do
          mapM_ (putStrLn . ("Warning: " <>) . show) warnings
          runFruit (fruit config)
    _ ->
      putStrLn "Usage: config-hs <config.yaml>"
