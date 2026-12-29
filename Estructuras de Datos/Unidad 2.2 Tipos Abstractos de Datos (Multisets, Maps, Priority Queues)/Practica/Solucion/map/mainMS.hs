import MultiSet 

ocurrencias :: String -> MultiSet Char
ocurrencias []     = emptyMS
ocurrencias (c:cs) = addMS c (ocurrencias cs) 

multiset1 :: MultiSet Int
multiset1 = addMS 3
          $ addMS 3
          $ addMS 2
          $ addMS 3
          $ addMS 5
          $ addMS 1
          $ emptyMS
          
multiset2 :: MultiSet Int
multiset2 = addMS 2
          $ addMS 1
          $ addMS 2
          $ addMS 4
          $ addMS 5
          $ addMS 1
          $ emptyMS