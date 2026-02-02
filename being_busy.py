#!/home/zchen/apps/env/easy353/bin/python3
# 2025.08.12
# Zed ZChen@rbge.org.uk

import sys
import gzip
import copy
import random
import string
import sys 
import time 


def slow_print(l):
#print(f"{output}")
  for letter in l:
    sys.stdout.write(letter)
    sys.stdout.flush()
    time.sleep(0.01)

#get samples vs species
def infinite_random():
  i,N=1,50
  while i >0:
    i+=1
    st=''.join(random.choice(string.ascii_uppercase + string.digits) for _ in range(N))
    for sub in range(2,N+13,11):
      st=st[:i%11+sub]+' '+st[i%11+sub-1:]
    output=f"processing SNP_{i}: {st}\n"
    slow_print(output)
    #reset
    if i == 123456789:
      i=1

def infinite_file(f):
  i=1
  while i>0:
    for l in open(f):
      slow_print(l)

def infinite_file_list(fs):
  i=1
  while i>0:
    for f in fs:
      for l in open(f):
        slow_print(l)


def main():
  dragon='/home/zchen/projects/rbge/zedchen/drawings/dragon.txt'
  skull='/home/zchen/projects/rbge/zedchen/drawings/skull1.txt'
  flowers='/home/zchen/projects/rbge/zedchen/drawings/daffodile.txt'
  #infinite_random()
  #infinite_file('/mnt/shared/scratch/zchen/Barcoding_km/SNP_salix/results/02_VCFs/CIN/hq_specific_allele_freq.csv')
  #infinite_file(dragon)
  #infinite_file(skull)
  infinite_file_list([dragon,skull,flowers])
main()