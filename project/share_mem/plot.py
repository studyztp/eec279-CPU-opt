import pandas as pd
import math
import matplotlib.pyplot as matplt

def plt(size, data):
    d = data[data['num_threads'] == size]
    matplt.scatter(size, d['average latency(cycle)'], label=size)
    
data = pd.read_csv("/home/studyztp/eec279/project/local_mem/local_mem_data.csv",skipinitialspace=True)
matplt.figure(figsize=(12,6.66))
matplt.plot(data['num_threads'],data['average latency(cycle)'])
for i in range(0,11):
    plt(pow(2,i),data=data)
matplt.legend(loc='upper left')
matplt.xscale('log', base=2)
matplt.grid(visible=True, which='major')
matplt.xlabel('threads used')
matplt.ylabel('latency (cycles)')
matplt.annotate("No-conflict latency is 22 cycles",
        xy=(data['num_threads'][0],data['average latency(cycle)'][0]),
        xytext=(3, 30),arrowprops=dict(arrowstyle="->", 
        connectionstyle="arc3,rad=.2"))
matplt.savefig("local_mem_latency.png")