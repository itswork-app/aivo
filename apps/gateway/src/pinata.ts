/**
 * Pinata IPFS Service for Aivo.sh
 * Handles decentralized storage for token imagery and narratives.
 */

const PINATA_JWT = process.env.PINATA_JWT;

export async function uploadToIPFS(file: File, name: string): Promise<string> {
  const formData = new FormData();
  formData.append('file', file);

  const metadata = JSON.stringify({
    name: name,
  });
  formData.append('pinataMetadata', metadata);

  const options = JSON.stringify({
    cidVersion: 0,
  });
  formData.append('pinataOptions', options);

  const response = await fetch('https://api.pinata.cloud/pinning/pinFileToIPFS', {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${PINATA_JWT}`,
    },
    body: formData,
  });

  if (!response.ok) {
    const errorBody = await response.text();
    throw new Error(`Pinata upload failed: ${response.statusText} - ${errorBody}`);
  }

  const result: any = await response.json();
  return result.IpfsHash;
}

export async function uploadMetadataToIPFS(
  name: string,
  description: string,
  imageCID: string
): Promise<string> {
  const data = JSON.stringify({
    pinataContent: {
      name: name,
      description: description,
      image: `ipfs://${imageCID}`,
      external_url: 'https://aivo.sh',
      attributes: [
        {
          trait_type: 'Genesis',
          value: 'Aivo Arena',
        },
      ],
    },
    pinataMetadata: {
      name: `${name}_metadata.json`,
    },
  });

  const response = await fetch('https://api.pinata.cloud/pinning/pinJSONToIPFS', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${PINATA_JWT}`,
    },
    body: data,
  });

  if (!response.ok) {
    throw new Error(`Pinata metadata upload failed: ${response.statusText}`);
  }

  const result: any = await response.json();
  return result.IpfsHash;
}
