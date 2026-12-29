cd /tmp/fb/emu; export Q=/tmp/fb/emu/v-$1 ROOTSQ=$PWD/$3 THR=40000000,3000; mkdir -p $Q out; python3 vm.py start $2; sleep 7; python3 vm.py sh 'cat /run/boot-times' > out/$1; python3 vm.py stop
