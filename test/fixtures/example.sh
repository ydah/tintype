# Generate and compile the parser
RUBYOPT=-W2 bundle exec lrama -d calc.y \
    && gcc -Wall calc.c -o calc 2>/dev/null
echo "$input" | ./calc
