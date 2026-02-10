import pandas as pd
import math
import matplotlib.pyplot as matplt

def plt(size, data):
    d = data[data['threads'] == size]
    matplt.plot(d["stride"], d['time'], label='%i threads' % size)
    
data = pd.read_csv("/home/studyztp/uc/eec279/project/share_mem/share_mem_data.csv",skipinitialspace=True)
matplt.figure(figsize=(12,6.66))
for i in range(0,11):
    plt(pow(2,i),data=data)
matplt.legend(loc='upper left')
matplt.xscale('log', base=2)
matplt.grid(visible=True, which='major')
matplt.xlabel('stride, test size = 64KB')
matplt.ylabel('latency (cycle)')
matplt.title("Shared Memory Latency")
matplt.annotate("No-conflict latency is 22 cycles",
        xy=(data['stride'][0],data['time'][0]),
        xytext=(1, 200),arrowprops=dict(arrowstyle="->", 
        connectionstyle="arc3,rad=.2"))
matplt.savefig("shared_mem_stride.png")