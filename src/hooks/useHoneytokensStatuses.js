import { useState, useEffect } from 'react';
import axios from 'axios';

function useHoneytokensStatuses() {
  const [honeytokensStatuses, setHoneytokensStatuses] = useState({});
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  const fetchStatuses = async (honeytokenName, userName=null) => {
    try {
        const response = await axios.get(`http://localhost:5000/api/honeytoken-status?honeytoken=${honeytokenName}`);
        setHoneytokensStatuses(prevStatuses => {
          const updatedData = response.data;
          const mergedStatuses = { ...prevStatuses };
          
          for (const [honeytokenName, honeytokenData] of Object.entries(updatedData)) {
            mergedStatuses[honeytokenName] = {
              ...prevStatuses[honeytokenName],
              ...honeytokenData,
            };
          }
          return mergedStatuses;
        });
        
    } catch (err) {
      setError('Failed to fetch honeytoken statuses: ' + err.message);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchStatuses('all');
  }, []);

  const updateStatus = async (honeytokenName, enabled, userName = null) => {
    setLoading(true);
    try {
      const endpoint = enabled ? '/api/enable-honeytokens' : '/api/disable-honeytokens';
      const response = await axios.post(`http://localhost:5000${endpoint}`, {
        honeytoken: honeytokenName,
        user: userName
      });

      if (response.data.error) {
        throw new Error(response.data.error);
      }

      await fetchStatuses(honeytokenName, userName);
      console.log(honeytokensStatuses)
      return true;
    } catch (err) {
      setError(`Failed to ${enabled ? 'enable' : 'disable'} ${honeytokenName}${userName ? ` for user ${userName}` : ''}: ${err.message}`);
      return false;
    } finally {
      setLoading(false);
    }
  };

  return { 
    honeytokensStatuses,
    loading, 
    error, 
    updateStatus,
    refreshStatuses: fetchStatuses 
  };
}

export default useHoneytokensStatuses; 