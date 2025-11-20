module Password where

-- PwdOp: A state monad whose state is the current password
newtype PwdOp a = PwdOp { runPwd :: String -> (a, String) }

-- Functor
instance Functor PwdOp where
    fmap f (PwdOp g) = PwdOp $ \st ->
        let (a, st') = g st
        in (f a, st')

-- Applicative
instance Applicative PwdOp where
    pure x = PwdOp $ \st -> (x, st)
    (PwdOp f) <*> (PwdOp g) = PwdOp $ \st ->
        let (fun, st1) = f st
            (a,  st2) = g st1
        in (fun a, st2)

-- Monad
instance Monad PwdOp where
    return = pure
    (PwdOp g) >>= f = PwdOp $ \st ->
        let (a, st1) = g st
            (PwdOp h) = f a
        in h st1


------------------------------------------------
-- Required functions
------------------------------------------------

-- Set the password (update the state)
setPassword :: String -> PwdOp ()
setPassword newPwd = PwdOp $ \_oldPwd -> ((), newPwd)

-- Check if input matches current password
checkPassword :: String -> PwdOp Bool
checkPassword pwd = PwdOp $ \st -> (pwd == st, st)

-- Run the entire password program with initial password = ""
runPwdOp :: PwdOp a -> a
runPwdOp op =
    let (result, _finalPwd) = runPwd op ""
    in result
