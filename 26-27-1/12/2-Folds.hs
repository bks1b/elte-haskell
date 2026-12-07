module Folds where

sum' :: Num a => [a] -> a
sum' (x : xs) = x + sum' xs
sum' _        = 0

{-
Általánosíthatnánk ezt a függvényt?
    Megadunk egy kezdőértéket (pl. 0),
    és egy művelettel (pl. +) egyenként "összehajtogatjuk" a lista elemeit

Valóban, ez egy általános hajtogatásnak a speciális esete (+) művelettel és 0 kezdőértékkel
    (elhangozhatott már, hogy minden programozási tétel visszavezethető az összegzésre)
-}
sum'' :: Num a => [a] -> a
sum'' xs = foldr (+) 0 xs

{-
Jobbról hajtogatás (egyszerű rekurzió):
> foldr f acc [x1, x2, ..., xn] == x1 `f` (x2 `f` (... `f` (xn `f` acc)))
                                == f x1 (f x2 (f ... (f xn acc)))
Balról hajtogatás (végrekurzió):
> foldl f acc [x1, x2, ..., xn] == (((acc `f` x1) `f` x2) `f` ...) `f` xn
                                == f (f (f (f acc x1) x2) ...) xn

Nem véletlen, hogy szinte minden modern nyelvben léteznek hajtogató függvények:
    Haskell, Erlang, Rust: fold
    Java, JS, Python, PHP: reduce
    C#:                    aggregate
    C++:                   accumulate
-}

-- foldr: felismerjük az előbbi összegzést?
foldRight :: (a -> b -> b) -> b -> [a] -> b
foldRight f acc (x : xs) = x `f` foldRight f acc xs
foldRight _ acc _        = acc

-- foldl: felismerjük a végrekurziót?
foldLeft :: (b -> a -> b) -> b -> [a] -> b
foldLeft f acc (x : xs) = foldLeft f (acc `f` x) xs
foldLeft _ acc _        = acc

-- a beépített függvények jellemzően mohó foldl'-t használnak
product' :: Num a => [a] -> a
product' xs = foldl' (*) 1 xs
-- product' [x1, x2, ..., xn] == (((1 * x1) * x2) * ...) * xn

-- logikai műveletekhez célszerű jobbról hajtogatni a lustaság miatt:
or' :: [Bool] -> Bool
or' xs = foldr (||) False xs
-- or' [x1, x2, ..., xn] == x1 || (x2 || (... || (xn || False)))

-- végtelen listákkal csak a "foldr" működik:
map' :: (a -> b) -> [a] -> [b]
map' f xs = foldr (\x acc -> f x : acc) [] xs
--                (\x -> (f x :))

{-
Gyakran lehet szükségünk az alábbi függvényekre
    Mit csinálhatnak?
    Ilyen általános típussal hányféle hozzárendelési szabály létezhet?
> :t id
id :: a -> a
> :t const
const :: a -> b -> a
> :t flip
flip :: (a -> b -> c) -> b -> a -> c
-}

id' :: a -> a
id' x = x

const' :: a -> b -> a
const' x _ = x

flip' :: (a -> b -> c) -> b -> a -> c
flip' f x y = f y x

-- Miért?
($:) :: (a -> b) -> a -> b
($:) = id

intersection :: Eq a => [a] -> [a] -> [a]
intersection xs ys = filter (flip elem xs) ys
{-                          \____________/
                    (`elem` xs) --/\-- (\x -> x `elem` xs)

Házi feladat végiggondolni, hogy az alábbi függvények tényleg átírhatóak-e a kommentekre

Az "error" függvényt nem tárgyaljuk idén
    Ha kiértékelésre kerül, akkor futási idejű hibát kapunk
    Különben nem zavar minket (lusta kiértékelés), és az "a" típusával bárhova illik
    (a beépített "undefined" hasonló, mint a mi "throw"-unk)
-}
throw :: a
throw = error "Ennek nem kéne kiértékelődnie"

length' :: [a] -> Int
length' xs = foldr (\_ acc -> acc + 1) 0 xs
--                 (const (+ 1))

head' :: [a] -> a
head' xs = foldr (\x _ -> x) throw xs
--               (const)

last' :: [a] -> a
last' xs = foldl (\_ x -> x) throw xs
--               (const id)

reverse' :: [a] -> [a]
reverse' xs = foldl (\acc x -> x : acc) [] xs
--                  (flip (:))

fix' :: (a -> a) -> a
fix' f = foldr (\_ x -> f x) throw [1..]
--             (const f)
