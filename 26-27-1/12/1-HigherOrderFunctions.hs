module HigherOrderFunctions where

import Data.Char
import Data.List
import Data.Function

-- gyakran kell egymásba ágyaznunk (komponálnunk) több függvényt:
intSqrt :: Integral a => a -> String
intSqrt x = show (floor (sqrt (fromIntegral x)))

-- szerencsére ($) segítségével ez olvashatóbb lehet:
intSqrt' :: Integral a => a -> String
intSqrt' x = show $ floor $ sqrt $ fromIntegral x

{-
> :i ($)
($) :: (a -> b) -> a -> b
f $ x = f x

infixl 10 szóköz
> ((f g) h) x == f g h x
infixr 0 $
> f (g (h x)) == f $ g $ h $ x
-}

-- Mit csinál a függvény, és milyen sorrendben?
factDigitSum :: Integer -> Int
factDigitSum n = sum $ map digitToInt $ show $ product [1..n]

-- Mit csinál a függvény?
operations :: Floating a => a -> a -> [a]
operations x y = map ($ x) [(+ y), (* y), (** y)]

-- párhuzamos feldolgozás egy adott művelettel:
dotProduct :: Num a => [a] -> [a] -> a
dotProduct v w = sum (zipWith (*) v w)

fibs, fibs', fibs'' :: [Integer]
-- (előző, következő) rendezett pár iterálásával:
fibs = map fst $ iterate (\(a, b) -> (b, a + b)) (0, 1)
-- szomszédos elemek rekurzív összeadásával:
fibs' = 0 : 1 : zipWith (+) fibs (drop 1 fibs)
-- rekurzió helyett fixpont-kombinátorral:
fibs'' = fix (\xs -> 0 : 1 : zipWith (+) xs (drop 1 xs))

-- Válasszuk ki a legnagyobb abszolút értékű számot!
maxAbs :: (Num a, Ord a) => [a] -> a
maxAbs xs = maximumBy (\x y -> abs x `compare` abs y) xs

-- Bontsunk fel egy stringet számokból és nem-számokból álló blokkokra!
groupNums :: String -> [String]
groupNums xs = groupBy (\x y -> isDigit x == isDigit y) xs

{-
Több "bájos" függvény létezik:
/---------------------------------------------------\
| groupBy   :: (a -> a -> Bool)     -> [a] -> [[a]] |
| nubBy     :: (a -> a -> Bool)     -> [a] ->  [a]  |
| sortBy    :: (a -> a -> Ordering) -> [a] ->  [a]  |
| maximumBy :: (a -> a -> Ordering) -> [a] ->   a   |
| minimumBy :: (a -> a -> Ordering) -> [a] ->   a   |
\---------------------------------------------------/

Az "Ordering" egy egyszerű összeg típus:
> :i Ordering
data Ordering = LT | EQ | GT
Gyakorlatban a "compare" függvénnyel állítjuk elő (relációsjel helyett):
> :t compare
compare :: Ord a => a -> a -> Ordering

Felismerhetjük az (a -> a -> c) mintát, amit általában így adunk meg:
> \x y -> f x `op` f y
           \   |   /
            \  \--+-- op :: b -> b -> c
             \___/
               \------ f :: a -> b
Szerencsére létezik egy "on" függvény (Data.Function),
    ami megspórolja nekünk ezt a gondolatmenetet,
    és sokkal olvashatóbbá teszi a kódot
> :t on
on :: (b -> b -> c) -> (a -> b) -> a -> a -> c
(op `on` f) x y = f x `op` f y
-}

maxAbs' :: (Num a, Ord a) => [a] -> a
maxAbs' xs = maximumBy (compare `on` abs) xs
--                     (comparing abs)

groupNums' :: String -> [String]
groupNums' xs = groupBy ((==) `on` isDigit) xs
