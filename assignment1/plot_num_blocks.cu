#include <iostream>
#include <math.h>

// function to add the elements of two arrays
__global__
void add(int n, float *x, float *y)
{
//   for (int i = 0; i < n; i++)
//       y[i] = x[i] + y[i];
  int index = blockIdx.x * blockDim.x + threadIdx.x;
  int stride = blockDim.x * gridDim.x;
  for (int i = index; i < n; i += stride)
    y[i] = x[i] + y[i];
}

int main(void)
{
  int N = 1<<20; // 1M elements

  float *x, *y;

  cudaMallocManaged(&x, N*sizeof(float));
  cudaMallocManaged(&y, N*sizeof(float));

  int blockSize = 512;
  int maxBlocks = 4096;
  
  cudaEvent_t start, stop;
  cudaEventCreate(&start);
  cudaEventCreate(&stop);

  for (int numBlocks=1; numBlocks<maxBlocks+1;numBlocks++) {
    for (int i = 0; i < N; i++) {
        x[i] = 1.0f;
        y[i] = 2.0f;
    }
    cudaEventRecord(start);
    add<<<numBlocks, blockSize>>>(N, x, y);
    cudaDeviceSynchronize();
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    float milliseconds = 0;
    cudaEventElapsedTime(&milliseconds, start, stop);
    float maxError = 0.0f;
    for (int i = 0; i < N; i++)
        maxError = fmax(maxError, fabs(y[i]-3.0f));
    std::cout << "Max error: " << maxError << std::endl;
    printf("thread: %i, blocks: %i \n", blockSize, numBlocks);
    printf("the time %f \n", milliseconds);
    printf("Bandwidth (GB/s): %f \n", (N/pow(10,6))*4*3/milliseconds);

  }

  cudaFree(x);
  cudaFree(y);
  cudaEventDestroy(start);
  cudaEventDestroy(stop);

  return 0;
}