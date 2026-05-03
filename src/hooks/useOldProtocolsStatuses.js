import { useState, useEffect } from 'react';
import axios from 'axios';

function useOldProtocolsStatuses() {
  const [oldProtocolsStatuses, setOldProtocolsStatuses] = useState({});
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  const fetchStatuses = async (oldProtocolName) => {
    try {

      if (true) {
        const response = await axios.get(`http://localhost:5000/api/old-protocol-status?oldProtocol=${oldProtocolName}`);

        setOldProtocolsStatuses(prevStatuses => {
          const updatedData = response.data;
          const mergedStatuses = { ...prevStatuses };
          
          for (const [oldProtocolName, oldProtocolData] of Object.entries(updatedData)) {
            mergedStatuses[oldProtocolName] = {
              ...prevStatuses[oldProtocolName],
              ...oldProtocolData,
            };
          }
          return mergedStatuses;
        });
      }
        
    } catch (err) {
      setError('Failed to fetch old protocols statuses: ' + err.message);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchStatuses('all');
  }, []);

  const updateStatus = async (oldProtocolName, enabled) => {
    setLoading(true);
    try {
      const endpoint = enabled ? '/api/enable-old-protocols' : '/api/disable-old-protocols';
      const response = await axios.post(`http://localhost:5000${endpoint}`, {
        oldProtocol: oldProtocolName
      });
      

      if (response.data.error) {
        throw new Error(response.data.error);
      }

      await fetchStatuses(oldProtocolName);

      return true;
    } catch (err) {
      setError(`Failed to ${enabled ? 'enable' : 'disable'} ${oldProtocolName}: ${err.message}`);
      return false;
    } finally {
      setLoading(false);
    }
  };

  return { 
    oldProtocolsStatuses,
    loading, 
    error, 
    updateStatus,
    refreshStatuses: fetchStatuses 
  };
}

export default useOldProtocolsStatuses; 