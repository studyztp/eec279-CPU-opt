#include <stdio.h>

const int SHARED_ELE = 16384;

__global__ void
test()
{
    extern __shared__ int testing[];
    for (int i = 0; i < SHARED_ELE; i++) {
        testing[i] = i;
    }
    for(int i = 0; i < SHARED_ELE; i++) {
        printf("i = %i \n", testing[i]);
    }
}

int
main(void)
{
    dim3 dimBlock(1,1);
    dim3 dimGrid(1,1);
    cudaError       err;
    int maxbytes = 65536; // 96 KB
    cudaFuncSetAttribute(test, cudaFuncAttributeMaxDynamicSharedMemorySize, maxbytes);

    test<<<dimGrid, dimBlock, maxbytes>>>();
    cudaDeviceSynchronize();
    err = cudaGetLastError();
    if (err != cudaSuccess) {
            printf("error: %s\n", cudaGetErrorString(err));
    }
}