// Lopez Robleda, Nicolas
// Rodriguez Lanza, Lucas

#define N 3
#define CAP 6

short max[N] = {2, 4, 3};   // Dinero maximo que necesita cada cliente
short loan[N] = 0;          // Cantidad prestada actualmente a cada cliente
short cash = CAP;           // Dinero disponible en el banco (inicialmente CAP)

active [N] proctype Client() {
    short request;

    do
    :: (loan[_pid] < max[_pid]) ->
        atomic {
            request = 1;
            do
            :: (request < max[_pid] - loan[_pid]) -> request++
            :: break
            od;
        }

        req: printf("C%d requests %d.   %d:[%d,%d,%d]\n",
                    _pid, request, cash, loan[0], loan[1], loan[2]);

        atomic {
            (cash >= request) ->
            cash = cash - request;
            loan[_pid] = loan[_pid] + request;
            printf("C%d got the money %d.   %d:[%d,%d,%d]\n",
                   _pid, request, cash, loan[0], loan[1], loan[2]);
            request = 0;
            assert(cash + loan[0] + loan[1] + loan[2] == CAP);
        }
        pay: skip;

    :: (loan[_pid] > 0) ->
        atomic {
            cash = cash + loan[_pid];
            printf("C%d returns its loan %d.   %d:[%d,%d,%d]\n",
                   _pid, loan[_pid], cash, loan[0], loan[1], loan[2]);
            loan[_pid] = 0;
            assert(cash + loan[0] + loan[1] + loan[2] == CAP);
        }
    od
}

// Comando para defensa:

// 1. ausencia de deadlocks:
// encontrar máximo CAP enq que haya 1 deadlock: 6
// spin -a bankloans.pml && gcc -DNOCLAIM -o pan pan.c && ./pan -m1000000
// si queremos ver trace de ejecución: spin -t bankloans.pml

// 2. safety:
// spin -a bankloans.pml && gcc -o pan -DSAFETY pan.c && ./pan -m1000000
// cash siempre entre 0 y CAP: spin -a -f '![](cash>=0 && cash<=CAP)' bankloans.pml && gcc -o pan -DSAFETY pan.c && ./pan -m1000000
// cada prestamo entre 0 y max: spin -a -f '![] (loan[0] >= 0 && loan[0] <= max[0] && loan[1] >= 0 && loan[1] <= max[1] && loan[2] >= 0 && loan[2] <= max[2])' bankloans.pml && gcc -o pan -DSAFETY pan.c && ./pan -m1000000

// 3. liveness:
// cliente que siempre pide, recibe dinero: spin -a bankloans.pml && gcc -o pan pan.c && ./pan -a -f -i -N p_pay0 -m1000000 && spin -t bankloans.pml
ltl p_pay0 { [](Client[0]@req -> <> Client[0]@pay) }
ltl p_pay1 { [](Client[1]@req -> <> Client[1]@pay) }
ltl p_pay2 { [](Client[2]@req -> <> Client[2]@pay) }