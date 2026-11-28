# Lesson 37 - using another package

You made a package `mathlib` with a function `double`. To use it in `app`:

    cd app
    niv add ../mathlib
    # now in app/src/niv.run:
    print(double(21))       # 42

    niv libs                # see what you added
    niv remove mathlib      # take it out
